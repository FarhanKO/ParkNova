<?php
require 'auth.php';
require_login('admin');
require 'db.php';

$id = (int)($_GET['id'] ?? 0);
$stmt = $pdo->prepare("SELECT user_id, user_type FROM `user` WHERE user_id = ?");
$stmt->execute([$id]);
$user = $stmt->fetch();

if (!$user) { header('Location: admin_dashboard.php'); exit; }

[$msg, $error] = $_SERVER['REQUEST_METHOD'] == 'POST'
    ? handle_account_post($pdo, $id, $_SESSION['user_id'], $_POST)
    : ['', ''];
$mobiles = mobiles_of($pdo, $id);

$vehicles = [];
if ($user['user_type'] == 'Customer') {
    $stmt = $pdo->prepare("SELECT license_plate, vehicle_type, access_status FROM vehicles WHERE user_id = ? ORDER BY license_plate");
    $stmt->execute([$id]);
    $vehicles = $stmt->fetchAll();
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Edit User - Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 p-10">
    <div class="max-w-lg mx-auto bg-white p-8 rounded shadow">
        <h2 class="text-xl font-bold mb-1">Edit User #<?php echo (int)$user['user_id']; ?></h2>
        <p class="text-sm text-gray-500 mb-6">Role: <span class="font-bold text-blue-600"><?php echo htmlspecialchars($user['user_type']); ?></span> (a user is either an Admin or a Customer, so the role is fixed)</p>

        <?php if($msg): ?><p class="mb-4 p-2 rounded bg-green-50 text-green-700 text-sm font-bold"><?php echo htmlspecialchars($msg); ?></p><?php endif; ?>
        <?php if($error): ?><p class="mb-4 p-2 rounded bg-red-50 text-red-600 text-sm font-bold"><?php echo htmlspecialchars($error); ?></p><?php endif; ?>

        <h3 class="text-sm font-bold mb-2">Mobile Numbers</h3>
        <ul class="mb-3 divide-y border rounded">
            <?php foreach($mobiles as $m): ?>
            <li class="flex justify-between items-center p-2">
                <span><?php echo htmlspecialchars($m); ?></span>
                <form method="POST"><button type="submit" name="remove_mobile" value="<?php echo htmlspecialchars($m); ?>" class="text-red-500 text-sm hover:underline">Remove</button></form>
            </li>
            <?php endforeach; ?>
        </ul>
        <form method="POST" class="flex gap-2 mb-6">
            <input type="text" name="mobile" placeholder="Add a mobile number" required class="flex-1 border p-2 rounded">
            <button type="submit" name="add_mobile" class="bg-blue-600 text-white px-4 py-2 rounded">Add</button>
        </form>

        <h3 class="text-sm font-bold mb-2">Reset Password</h3>
        <form method="POST" class="flex gap-2 mb-6">
            <input type="password" name="password" placeholder="New password" required minlength="6" class="flex-1 border p-2 rounded">
            <button type="submit" name="change_password" class="bg-blue-600 text-white px-4 py-2 rounded">Save</button>
        </form>

        <?php if($user['user_type'] == 'Customer'): ?>
        <h3 class="text-sm font-bold mb-2">Vehicles</h3>
        <ul class="mb-6 text-sm">
            <?php foreach($vehicles as $v): ?>
                <li><?php echo htmlspecialchars($v['license_plate'] . ' (' . $v['vehicle_type'] . ', ' . $v['access_status'] . ')'); ?></li>
            <?php endforeach; ?>
            <?php if(empty($vehicles)): ?><li class="text-gray-500 italic">No vehicles yet.</li><?php endif; ?>
        </ul>
        <?php endif; ?>

        <a href="admin_dashboard.php" class="bg-gray-500 text-white px-4 py-2 rounded">Back</a>
    </div>
</body>
</html>
