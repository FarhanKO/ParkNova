<?php
require 'auth.php';
require_login('admin');
require 'db.php';

// Handle Delete (admins cannot be deleted here)
if (isset($_GET['delete'])) {
    // A customer whose vehicle is parked must be checked out first, or the slot would stay Occupied with no vehicle
    $stmt = $pdo->prepare("SELECT 1 FROM parking_slot s JOIN vehicles v ON v.license_plate = s.license_plate WHERE v.user_id = ?");
    $stmt->execute([$_GET['delete']]);
    if ($stmt->fetch()) {
        header('Location: admin_dashboard.php?msg=' . urlencode('This customer has a parked vehicle. Check it out on the Live Parking Map first.'));
        exit;
    }
    $stmt = $pdo->prepare("DELETE FROM `user` WHERE user_id = ? AND user_type <> 'Admin'");
    $stmt->execute([$_GET['delete']]);
    if ($stmt->rowCount()) {
        log_action($pdo, $_SESSION['user_id'], 'Deleted user #' . (int)$_GET['delete']);
    }
    header('Location: admin_dashboard.php?msg=User Deleted');
    exit;
}

// Fetch Users with their mobile numbers and activity frequency (derived, from the v_user_activity view)
$users = $pdo->query("
    SELECT u.user_id, u.user_type, a.activity_frequency,
           GROUP_CONCAT(m.mobile_no ORDER BY m.mobile_no SEPARATOR ', ') AS mobiles
    FROM `user` u
    JOIN v_user_activity a ON a.user_id = u.user_id
    LEFT JOIN mobile m ON m.user_id = u.user_id
    GROUP BY u.user_id, u.user_type, a.activity_frequency
    ORDER BY u.user_type, u.user_id
")->fetchAll();

// Fetch Slots Summary
$slot_stats = $pdo->query("SELECT occupancy AS status, COUNT(*) AS count FROM parking_slot GROUP BY occupancy ORDER BY occupancy")->fetchAll();
$blocked = $pdo->query("SELECT COUNT(*) FROM vehicles WHERE access_status = 'Blocked'")->fetchColumn();
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - Smart Parking</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-50">
    <nav class="bg-blue-600 text-white p-4 flex justify-between items-center shadow-lg">
        <h1 class="text-xl font-bold">Admin Portal</h1>
        <div class="flex items-center gap-4">
            <span>Welcome, <?php echo htmlspecialchars($_SESSION['user']); ?></span>
            <a href="profile.php" class="bg-blue-500 hover:bg-blue-700 px-3 py-1 rounded text-sm transition">Profile</a>
            <a href="logout.php" class="bg-red-500 hover:bg-red-600 px-3 py-1 rounded text-sm transition">Logout</a>
        </div>
    </nav>

    <div class="container mx-auto p-6">
        <!-- Quick Navigation -->
        <div class="flex gap-4 mb-8">
            <a href="manage_slots.php" class="bg-white border border-blue-600 text-blue-600 px-4 py-2 rounded font-bold hover:bg-blue-600 hover:text-white transition">Manage Slots</a>
            <a href="active_sessions.php" class="bg-white border border-blue-600 text-blue-600 px-4 py-2 rounded font-bold hover:bg-blue-600 hover:text-white transition">Live Parking Map</a>
            <a href="monitoring.php" class="bg-white border border-blue-600 text-blue-600 px-4 py-2 rounded font-bold hover:bg-blue-600 hover:text-white transition">Team Monitoring</a>
        </div>

        <?php if (isset($_GET['msg'])): ?>
            <p class="mb-6 p-3 rounded bg-blue-50 text-blue-700 font-bold"><?php echo htmlspecialchars($_GET['msg']); ?></p>
        <?php endif; ?>

        <!-- Stats Summary -->
        <div class="grid grid-cols-1 md:grid-cols-4 gap-4 mb-8">
            <?php foreach($slot_stats as $stat): ?>
                <div class="bg-white p-4 rounded-lg shadow border-l-4 border-blue-500">
                    <p class="text-gray-500 text-sm uppercase font-bold"><?php echo $stat['status'] == 'Free' ? 'Available' : 'Occupied'; ?> Slots</p>
                    <p class="text-2xl font-bold"><?php echo $stat['count']; ?></p>
                </div>
            <?php endforeach; ?>
            <div class="bg-white p-4 rounded-lg shadow border-l-4 border-red-500">
                <p class="text-gray-500 text-sm uppercase font-bold">Blocked Vehicles</p>
                <p class="text-2xl font-bold"><?php echo (int)$blocked; ?></p>
            </div>
        </div>

        <!-- User Management Section -->
        <div class="bg-white rounded-lg shadow overflow-hidden">
            <div class="p-4 border-b bg-gray-50 flex justify-between items-center">
                <h2 class="text-lg font-bold text-gray-800">User Management</h2>
                <a href="add_user.php" class="bg-green-600 text-white px-4 py-2 rounded text-sm hover:bg-green-700 transition">Add New User</a>
            </div>

            <table class="w-full text-left border-collapse">
                <thead class="bg-gray-100 text-gray-700 text-sm uppercase">
                    <tr>
                        <th class="p-4">User ID</th>
                        <th class="p-4">Mobile Numbers</th>
                        <th class="p-4">Role</th>
                        <th class="p-4">Activity</th>
                        <th class="p-4 text-center">Actions</th>
                    </tr>
                </thead>
                <tbody class="text-gray-600">
                    <?php foreach($users as $user): ?>
                    <tr class="border-b hover:bg-gray-50">
                        <td class="p-4 font-medium">#<?php echo (int)$user['user_id']; ?></td>
                        <td class="p-4"><?php echo htmlspecialchars($user['mobiles'] ?? '-'); ?></td>
                        <td class="p-4 font-semibold text-blue-600"><?php echo htmlspecialchars($user['user_type']); ?></td>
                        <td class="p-4"><?php echo (int)$user['activity_frequency']; ?> actions</td>
                        <td class="p-4 text-center">
                            <a href="edit_user.php?id=<?php echo (int)$user['user_id']; ?>" class="text-blue-600 hover:underline mr-3">Edit</a>
                            <?php if($user['user_type'] != 'Admin'): ?>
                                <a href="?delete=<?php echo (int)$user['user_id']; ?>" class="text-red-600 hover:underline" onclick="return confirm('Delete this user, their vehicles and reviews?')">Delete</a>
                            <?php endif; ?>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>
