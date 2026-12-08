<?php
require 'auth.php';
require_login('admin');
require 'db.php';

// Handle Checkout. Parking Slot holds the session (entry and exit time), so checkout
// records the exit time and frees the slot; the entry and exit times stay on the slot.
if (isset($_GET['zone'], $_GET['slot'])) {
    $stmt = $pdo->prepare("SELECT license_plate FROM parking_slot WHERE zone_id = ? AND slot_id = ? AND occupancy = 'Occupied'");
    $stmt->execute([$_GET['zone'], $_GET['slot']]);
    $plate = $stmt->fetchColumn();

    if ($plate) {
        $stmt = $pdo->prepare("
            UPDATE parking_slot
            SET exit_time = NOW(), occupancy = 'Free', license_plate = NULL
            WHERE zone_id = ? AND slot_id = ? AND occupancy = 'Occupied'
        ");
        $stmt->execute([$_GET['zone'], $_GET['slot']]);
        log_action($pdo, $_SESSION['user_id'], "Checkout: vehicle $plate left slot {$_GET['slot']}");
        header('Location: active_sessions.php?msg=Session Completed'); exit;
    }
}

// Fetch Active Sessions (occupied slots), with the derived duration
$sessions = $pdo->query("
    SELECT d.zone_id, d.slot_id, d.license_plate, d.entry_time, d.duration_minutes,
           v.user_id, v.vehicle_type, p.zone_name
    FROM v_slot_duration d
    JOIN parking_slot s ON s.zone_id = d.zone_id AND s.slot_id = d.slot_id
    JOIN parking_area p ON p.zone_id = d.zone_id
    JOIN vehicles v ON v.license_plate = d.license_plate
    WHERE s.occupancy = 'Occupied'
    ORDER BY d.entry_time DESC
")->fetchAll();
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Active Sessions - Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100">
    <nav class="bg-blue-600 text-white p-4 flex justify-between items-center shadow-lg">
        <h1 class="text-xl font-bold">Live Parking Map</h1>
        <a href="admin_dashboard.php" class="text-sm border border-white px-3 py-1 rounded hover:bg-white hover:text-blue-600 transition">Back to Dashboard</a>
    </nav>

    <div class="container mx-auto p-6">
        <?php if (isset($_GET['msg'])): ?>
            <p class="mb-4 p-3 rounded bg-blue-50 text-blue-700 font-bold"><?php echo htmlspecialchars($_GET['msg']); ?></p>
        <?php endif; ?>
        <div class="bg-white rounded-lg shadow overflow-hidden">
            <div class="p-4 border-b bg-gray-50">
                <h2 class="text-lg font-bold text-gray-800">Currently Parked Vehicles</h2>
            </div>

            <table class="w-full text-left font-sans">
                <thead class="bg-gray-100 text-gray-700 text-sm">
                    <tr>
                        <th class="p-4">Slot</th>
                        <th class="p-4">Vehicle Plate</th>
                        <th class="p-4">Owner</th>
                        <th class="p-4">Entry Time</th>
                        <th class="p-4">Duration</th>
                        <th class="p-4 text-center">Action</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach($sessions as $session): ?>
                    <tr class="border-b hover:bg-blue-50 transition">
                        <td class="p-4"><span class="bg-blue-600 text-white px-2 py-1 rounded font-bold"><?php echo htmlspecialchars($session['slot_id']); ?></span> <span class="text-xs text-gray-500"><?php echo htmlspecialchars($session['zone_name']); ?></span></td>
                        <td class="p-4 font-bold text-gray-800"><?php echo htmlspecialchars($session['license_plate']); ?> <span class="text-xs font-normal text-gray-500"><?php echo htmlspecialchars($session['vehicle_type']); ?></span></td>
                        <td class="p-4 text-sm">Customer #<?php echo (int)$session['user_id']; ?></td>
                        <td class="p-4 text-sm"><?php echo htmlspecialchars($session['entry_time']); ?></td>
                        <td class="p-4 text-sm"><?php echo (int)$session['duration_minutes']; ?> min</td>
                        <td class="p-4 text-center">
                            <a href="?zone=<?php echo urlencode($session['zone_id']); ?>&slot=<?php echo urlencode($session['slot_id']); ?>" class="bg-red-500 text-white px-4 py-1 rounded text-xs font-bold hover:bg-red-600 transition" onclick="return confirm('End this parking session?')">Checkout</a>
                        </td>
                    </tr>
                    <?php endforeach; ?>

                    <?php if(empty($sessions)): ?>
                    <tr>
                        <td colspan="6" class="p-8 text-center text-gray-500 italic">No vehicles currently parked.</td>
                    </tr>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>
