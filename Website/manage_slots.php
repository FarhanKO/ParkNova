<?php
session_start();
if (!isset($_SESSION['user']) || $_SESSION['role'] != 'admin') {
    header('Location: index.php');
    exit();
}
require 'db.php';

$slot_types = ['Standard', 'Emergency', 'VIP'];

// Handle Add Zone
if (isset($_POST['add_zone'])) {
    $stmt = $pdo->prepare("INSERT INTO Parking_Area (zone_name, capacity) VALUES (?, ?)");
    $stmt->execute([trim($_POST['zone_name']), max(1, (int)$_POST['capacity'])]);
    header('Location: manage_slots.php?msg=Zone Created'); exit;
}

// Handle Add Slot
if (isset($_POST['add_slot'])) {
    $zone  = $_POST['zone_id'] !== '' ? (int)$_POST['zone_id'] : null;
    $floor = (int)$_POST['floor_level'];
    $type  = in_array($_POST['slot_type'], $slot_types, true) ? $_POST['slot_type'] : 'Standard';
    $stmt = $pdo->prepare("INSERT INTO Slot (zone_id, floor_level, slot_type) VALUES (?, ?, ?)");
    $stmt->execute([$zone, $floor, $type]);
    header('Location: manage_slots.php?msg=Slot Created'); exit;
}

// Handle Delete (an occupied slot cannot be removed)
if (isset($_GET['delete'])) {
    $stmt = $pdo->prepare("DELETE FROM Slot WHERE slot_id = ? AND occupancy = 0");
    $stmt->execute([$_GET['delete']]);
    $msg = $stmt->rowCount() ? 'Slot Deleted' : 'Slot is occupied and was not deleted';
    header('Location: manage_slots.php?msg=' . urlencode($msg)); exit;
}

$zones = $pdo->query("SELECT zone_id, zone_name FROM Parking_Area ORDER BY zone_name")->fetchAll();
$slots = $pdo->query("
    SELECT s.slot_id, s.floor_level, s.slot_type, s.occupancy, p.zone_name
    FROM Slot s
    LEFT JOIN Parking_Area p ON p.zone_id = s.zone_id
    ORDER BY p.zone_name, s.floor_level, s.slot_id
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
            <!-- Add Form -->
            <div class="bg-white p-6 rounded shadow h-fit">
                <?php if (isset($_GET['msg'])): ?>
                    <p class="mb-4 p-2 rounded bg-blue-50 text-blue-700 text-sm font-bold"><?php echo htmlspecialchars($_GET['msg']); ?></p>
                <?php endif; ?>
                <h2 class="text-lg font-bold mb-4">Add New Slot</h2>
                <form method="POST">
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Zone</label>
                        <select name="zone_id" class="w-full border p-2 rounded">
                            <?php foreach($zones as $zone): ?>
                                <option value="<?php echo (int)$zone['zone_id']; ?>"><?php echo htmlspecialchars($zone['zone_name']); ?></option>
                            <?php endforeach; ?>
                            <option value="">No zone</option>
                        </select>
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Floor Level</label>
                        <input type="number" name="floor_level" value="0" required class="w-full border p-2 rounded">
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Type</label>
                        <select name="slot_type" class="w-full border p-2 rounded">
                            <?php foreach($slot_types as $t): ?>
                                <option value="<?php echo $t; ?>"><?php echo $t; ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                    <button type="submit" name="add_slot" class="w-full bg-blue-600 text-white py-2 rounded font-bold">Create Slot</button>
                </form>

                <h2 class="text-lg font-bold mt-8 mb-4">Add New Zone</h2>
                <form method="POST">
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Zone Name</label>
                        <input type="text" name="zone_name" maxlength="100" required class="w-full border p-2 rounded">
                    </div>
                    <div class="mb-4">
                        <label class="block text-sm font-bold mb-2">Capacity</label>
                        <input type="number" name="capacity" min="1" value="50" required class="w-full border p-2 rounded">
                    </div>
                    <button type="submit" name="add_zone" class="w-full bg-gray-700 text-white py-2 rounded font-bold">Create Zone</button>
                </form>
            </div>

            <!-- Slots List -->
            <div class="md:col-span-2 bg-white rounded shadow overflow-hidden">
                <table class="w-full text-left">
                    <thead class="bg-gray-50 border-b">
                        <tr>
                            <th class="p-4">Slot</th>
                            <th class="p-4">Zone / Floor</th>
                            <th class="p-4">Type</th>
                            <th class="p-4">Status</th>
                            <th class="p-4 text-center">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach($slots as $slot): ?>
                        <tr class="border-b">
                            <td class="p-4 font-bold">S<?php echo (int)$slot['slot_id']; ?></td>
                            <td class="p-4"><?php echo htmlspecialchars(($slot['zone_name'] ?? 'No zone') . ' / Floor ' . ($slot['floor_level'] ?? '-')); ?></td>
                            <td class="p-4"><?php echo htmlspecialchars($slot['slot_type']); ?></td>
                            <td class="p-4">
                                <span class="px-2 py-1 rounded text-xs font-bold <?php echo !$slot['occupancy'] ? 'bg-green-100 text-green-700' : 'bg-gray-100 text-gray-700'; ?>">
                                    <?php echo $slot['occupancy'] ? 'Occupied' : 'Available'; ?>
                                </span>
                            </td>
                            <td class="p-4 text-center">
                                <a href="?delete=<?php echo (int)$slot['slot_id']; ?>" class="text-red-500 hover:underline" onclick="return confirm('Delete this slot?')">Remove</a>
                            </td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>
