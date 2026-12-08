<?php
require 'auth.php';
require_login('admin');
require 'db.php';

$msg = '';
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $mobile = trim($_POST['mobile'] ?? '');
    $role = ($_POST['role'] ?? '') === 'Admin' ? 'Admin' : 'Customer';
    $password = $_POST['password'] ?? '';

    if (!valid_mobile($mobile)) {
        $msg = "Enter a valid mobile number (digits only).";
    } elseif (strlen($password) < 6) {
        $msg = "The password must be at least 6 characters.";
    } elseif (mobile_taken($pdo, $mobile)) {
        $msg = "This mobile number already belongs to another user.";
    } else {
        try {
            $pdo->beginTransaction();
            $id = create_user($pdo, $role, $password, $mobile);
            log_action($pdo, $_SESSION['user_id'], "Created user #$id, Role: $role");
            $pdo->commit();
            header('Location: admin_dashboard.php?msg=' . urlencode("User #$id added")); exit;
        } catch (Exception $e) {
            $pdo->rollBack();
            $msg = "Database Error: " . $e->getMessage();
        }
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add User - Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 p-10">
    <div class="max-w-lg mx-auto bg-white p-8 rounded shadow">
        <h2 class="text-xl font-bold mb-6">Create New User</h2>
        <?php if($msg): ?><p class="text-red-500 mb-4"><?php echo htmlspecialchars($msg); ?></p><?php endif; ?>
        <form method="POST">
            <div class="mb-4">
                <label class="block text-sm font-bold mb-2">Mobile Number</label>
                <input type="text" name="mobile" required class="w-full border p-2 rounded">
                <p class="text-xs text-gray-500 mt-1">The User ID is assigned automatically. The user can sign in with either.</p>
            </div>
            <div class="mb-4">
                <label class="block text-sm font-bold mb-2">Password</label>
                <input type="password" name="password" required minlength="6" class="w-full border p-2 rounded">
            </div>
            <div class="mb-4">
                <label class="block text-sm font-bold mb-2">Role</label>
                <select name="role" class="w-full border p-2 rounded">
                <option value="Customer">Customer</option>
                <option value="Admin">Admin</option>
                </select>
            </div>
            <div class="flex gap-4">
                <button type="submit" class="bg-blue-600 text-white px-4 py-2 rounded">Save User</button>
                <a href="admin_dashboard.php" class="bg-gray-500 text-white px-4 py-2 rounded">Cancel</a>
            </div>
        </form>
    </div>
</body>
</html>
