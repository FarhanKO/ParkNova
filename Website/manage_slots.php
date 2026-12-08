<?php
require 'auth.php';
require_login('admin');
require 'db.php';

$slot_types = ['Standard', 'Emergency', 'VIP'];

function back($msg) {
    header('Location: manage_slots.php?msg=' . urlencode($msg));
    exit;
}

try {
    // Handle Add Zone (the admin who creates it manages it)
    if (isset($_POST['add_zone'])) {
        $zone_id = strtoupper(trim($_POST['zone_id']));
        if (!preg_match('/^[A-Z0-9-]{1,10}$/', $zone_id)) back('Zone ID: up to 10 letters, digits or dashes');
        $stmt = $pdo->prepare("INSERT INTO parking_area (zone_id, zone_name, capacity, admin_id) VALUES (?, ?, ?, ?)");
        $stmt->execute([$zone_id, mb_substr(trim($_POST['zone_name']), 0, 50), max(1, (int)$_POST['capacity']), $_SESSION['user_id']]);
        log_action($pdo, $_SESSION['user_id'], "Created parking area $zone_id");
        back('Zone Created');
    }

    // Handle Add Category
    if (isset($_POST['add_category'])) {
        $stmt = $pdo->prepare("INSERT INTO vehicle_category (cat_type) VALUES (?)");
        $stmt->execute([mb_substr(trim($_POST['cat_type']), 0, 50)]);
        back('Category Created');
    }

    // Handle Add Slot (a weak entity: its key is Zone ID + Slot ID)
    if (isset($_POST['add_slot'])) {
        $zone_id = $_POST['zone_id'];
        $slot_id = strtoupper(trim($_POST['slot_id']));
        if (!preg_match('/^[A-Z0-9-]{1,10}$/', $slot_id)) back('Slot ID: up to 10 letters, digits or dashes');
        $type = in_array($_POST['slot_type'], $slot_types, true) ? $_POST['slot_type'] : 'Standard';

        $stmt = $pdo->prepare("SELECT capacity, (SELECT COUNT(*) FROM parking_slot s WHERE s.zone_id = p.zone_id) AS used FROM parking_area p WHERE zone_id = ?");
        $stmt->execute([$zone_id]);
        $zone = $stmt->fetch();
        if (!$zone) back('Pick a zone');
        if ($zone['used'] >= $zone['capacity']) back("Zone $zone_id is full (capacity {$zone['capacity']})");

        $stmt = $pdo->prepare("INSERT INTO parking_slot (zone_id, slot_id, floor_level, slot_type, cat_id) VALUES (?, ?, ?, ?, ?)");
        $stmt->execute([$zone_id, $slot_id, (int)$_POST['floor_level'], $type, (int)$_POST['cat_id']]);
        log_action($pdo, $_SESSION['user_id'], "Created slot $slot_id in zone $zone_id");
        back('Slot Created');
    }

    // Handle Delete (an occupied slot, or one with payment slips, cannot be removed)
    if (isset($_GET['delete_zone'], $_GET['delete_slot'])) {
        $stmt = $pdo->prepare("DELETE FROM parking_slot WHERE zone_id = ? AND slot_id = ? AND occupancy = 'Free'");
        $stmt->execute([$_GET['delete_zone'], $_GET['delete_slot']]);
        if (!$stmt->rowCount()) back('Slot is occupied and was not deleted');
        log_action($pdo, $_SESSION['user_id'], "Deleted slot {$_GET['delete_slot']} in zone {$_GET['delete_zone']}");
        back('Slot Deleted');
    }
} catch (PDOException $e) {
    if ($e->getCode() === '23000') {
        back(isset($_GET['delete_slot']) ? 'This slot has payment slips, so it cannot be deleted' : 'That ID already exists');
    }
    throw $e;
}

$zones = $pdo->query("
    SELECT p.zone_id, p.zone_name, p.capacity, p.admin_id, COUNT(s.slot_id) AS used
    FROM parking_area p
    LEFT JOIN parking_slot s ON s.zone_id = p.zone_id
    GROUP BY p.zone_id, p.zone_name, p.capacity, p.admin_id
    ORDER BY p.zone_id
")->fetchAll();
$categories = $pdo->query("SELECT cat_id, cat_type FROM vehicle_category ORDER BY cat_type")->fetchAll();
$slots = $pdo->query("
    SELECT s.zone_id, s.slot_id, s.floor_level, s.slot_type, s.occupancy, s.license_plate, p.zone_name, c.cat_type
    FROM parking_slot s
    JOIN parking_area p ON p.zone_id = s.zone_id
    JOIN vehicle_category c ON c.cat_id = s.cat_id
    ORDER BY s.zone_id, s.floor_level, s.slot_id
")->fetchAll();
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Slots - Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100">
    <nav class="bg-blue-600 text-white p-4 flex justify-between items-center shadow-lg">
        <h1 class="text-xl font-bold">Slot Management</h1>
        <a href="admin_dashboard.php" class="text-sm border border-white px-3 py-1 rounded hover:bg-white hover:text-blue-600 transition">Back to Dashboard</a>
    </nav>

    <div class="container mx-auto p-6">
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
            <!-- Forms -->
            <div class="bg-white p-6 rounded shadow h-fit">
                <?php if (isset($_GET['msg'])): ?>
                    <p class="mb-4 p-2 rounded bg-blue-50 text-blue-700 text-sm font-bold"><?php echo htmlspecialchars($_GET['msg']); ?></p>
                <?php endif; ?>

                <h2 class="text-lg font-bold mb-4">Add New Slot</h2>
                <?php if (!$zones || !$categories): ?>
                    <p class="text-sm text-gray-500 mb-4">Add a zone and a vehicle category first.</p>
                <?php else: ?>
                <form method="POST">
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Zone</label>
                        <select name="zone_id" class="w-full border p-2 rounded">
                            <?php foreach($zones as $zone): ?>
                                <option value="<?php echo htmlspecialchars($zone['zone_id']); ?>"><?php echo htmlspecialchars($zone['zone_id'] . ' - ' . $zone['zone_name'] . ' (' . $zone['used'] . '/' . $zone['capacity'] . ')'); ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Slot ID (e.g. A-05)</label>
                        <input type="text" name="slot_id" maxlength="10" required class="w-full border p-2 rounded">
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Floor Level</label>
                        <input type="number" name="floor_level" value="0" min="-128" max="127" required class="w-full border p-2 rounded">
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Type</label>
                        <select name="slot_type" class="w-full border p-2 rounded">
                            <?php foreach($slot_types as $t): ?>
                                <option value="<?php echo $t; ?>"><?php echo $t; ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Vehicle Category</label>
                        <select name="cat_id" class="w-full border p-2 rounded">
                            <?php foreach($categories as $c): ?>
                                <option value="<?php echo (int)$c['cat_id']; ?>"><?php echo htmlspecialchars($c['cat_type']); ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                    <button type="submit" name="add_slot" class="w-full bg-blue-600 text-white py-2 rounded font-bold">Create Slot</button>
                </form>
                <?php endif; ?>

                <h2 class="text-lg font-bold mt-8 mb-4">Add New Zone</h2>
                <form method="POST">
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Zone ID (e.g. C)</label>
                        <input type="text" name="zone_id" maxlength="10" required class="w-full border p-2 rounded">
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Zone Name</label>
                        <input type="text" name="zone_name" maxlength="50" required class="w-full border p-2 rounded">
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Capacity</label>
                        <input type="number" name="capacity" min="1" value="10" required class="w-full border p-2 rounded">
                    </div>
                    <button type="submit" name="add_zone" class="w-full bg-gray-700 text-white py-2 rounded font-bold">Create Zone</button>
                </form>

                <h2 class="text-lg font-bold mt-8 mb-4">Add Vehicle Category</h2>
                <form method="POST" class="flex gap-2">
                    <input type="text" name="cat_type" maxlength="50" placeholder="e.g. SUV" required class="flex-1 border p-2 rounded">
                    <button type="submit" name="add_category" class="bg-gray-700 text-white px-4 py-2 rounded font-bold">Add</button>
                </form>
            </div>

            <!-- Slots List -->
            <div class="md:col-span-2 bg-white rounded shadow overflow-hidden h-fit">
                <table class="w-full text-left">
                    <thead class="bg-gray-50 border-b">
                        <tr>
                            <th class="p-4">Slot</th>
                            <th class="p-4">Zone / Floor</th>
                            <th class="p-4">Type</th>
                            <th class="p-4">Category</th>
                            <th class="p-4">Status</th>
                            <th class="p-4 text-center">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach($slots as $slot): ?>
                        <tr class="border-b">
                            <td class="p-4 font-bold"><?php echo htmlspecialchars($slot['slot_id']); ?></td>
                            <td class="p-4"><?php echo htmlspecialchars($slot['zone_name'] . ' / Floor ' . $slot['floor_level']); ?></td>
                            <td class="p-4"><?php echo htmlspecialchars($slot['slot_type']); ?></td>
                            <td class="p-4"><?php echo htmlspecialchars($slot['cat_type']); ?></td>
                            <td class="p-4">
                                <span class="px-2 py-1 rounded text-xs font-bold <?php echo $slot['occupancy'] == 'Free' ? 'bg-green-100 text-green-700' : 'bg-gray-100 text-gray-700'; ?>">
                                    <?php echo $slot['occupancy'] == 'Free' ? 'Available' : 'Occupied: ' . htmlspecialchars($slot['license_plate'] ?? ''); ?>
                                </span>
                            </td>
                            <td class="p-4 text-center">
                                <?php if($slot['occupancy'] == 'Free'): ?>
                                <a href="?delete_zone=<?php echo urlencode($slot['zone_id']); ?>&delete_slot=<?php echo urlencode($slot['slot_id']); ?>" class="text-red-500 hover:underline" onclick="return confirm('Delete this slot?')">Remove</a>
                                <?php endif; ?>
                            </td>
                        </tr>
                        <?php endforeach; ?>
                        <?php if(empty($slots)): ?>
                        <tr><td colspan="6" class="p-8 text-center text-gray-500 italic">No slots yet.</td></tr>
                        <?php endif; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>
