<?php
// Shared helpers for login, roles and users.
// The schema diagram has no username: a user is identified by User ID or by one of their mobile numbers.

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Send the visitor to the login page unless they are logged in (with the given role, if any).
function require_login($role = null) {
    if (!isset($_SESSION['user_id'])) {
        header('Location: index.php');
        exit();
    }
    if ($role !== null && $_SESSION['role'] !== $role) {
        header('Location: ' . ($_SESSION['role'] === 'admin' ? 'admin_dashboard.php' : 'customer_dashboard.php'));
        exit();
    }
}

// "Admin #1", "Customer #3"
function user_label($user_type, $user_id) {
    return ucfirst(strtolower($user_type)) . ' #' . (int)$user_id;
}

// New passwords are stored with password_hash(). The sample data uses SHA-256 hex hashes, so accept those too.
function check_password($plain, $stored) {
    if (password_verify($plain, $stored)) {
        return true;
    }
    return strlen($stored) === 64 && ctype_xdigit($stored) && hash_equals(strtolower($stored), hash('sha256', $plain));
}

// Find a user by mobile number, or else by User ID.
function find_user(PDO $pdo, $login) {
    $login = trim($login);
    $stmt = $pdo->prepare("SELECT u.user_id, u.password, u.user_type FROM mobile m JOIN `user` u ON u.user_id = m.user_id WHERE m.mobile_no = ? LIMIT 1");
    $stmt->execute([$login]);
    $user = $stmt->fetch();
    if (!$user && ctype_digit($login)) {
        $stmt = $pdo->prepare("SELECT user_id, password, user_type FROM `user` WHERE user_id = ?");
        $stmt->execute([$login]);
        $user = $stmt->fetch();
    }
    return $user;
}

// A mobile number may belong to only one user, so it can be used to log in.
function mobile_taken(PDO $pdo, $mobile, $except_user_id = 0) {
    $stmt = $pdo->prepare("SELECT 1 FROM mobile WHERE mobile_no = ? AND user_id <> ?");
    $stmt->execute([$mobile, $except_user_id]);
    return (bool)$stmt->fetch();
}

function valid_mobile($mobile) {
    return (bool)preg_match('/^\+?[0-9]{6,14}$/', $mobile);
}

// Create a user, its Admin/Customer subclass row and its first mobile number. Returns the new User ID.
function create_user(PDO $pdo, $role, $password, $mobile) {
    $role = $role === 'Admin' ? 'Admin' : 'Customer';
    $stmt = $pdo->prepare("INSERT INTO `user` (password, user_type) VALUES (?, ?)");
    $stmt->execute([password_hash($password, PASSWORD_DEFAULT), $role]);
    $id = (int)$pdo->lastInsertId();
    $pdo->prepare($role === 'Admin' ? "INSERT INTO admin (user_id) VALUES (?)" : "INSERT INTO customer (user_id) VALUES (?)")->execute([$id]);
    $pdo->prepare("INSERT INTO mobile (user_id, mobile_no) VALUES (?, ?)")->execute([$id, $mobile]);
    return $id;
}

function log_action(PDO $pdo, $user_id, $action, $anomaly = false) {
    $stmt = $pdo->prepare("INSERT INTO sys_act_log (actions, anomaly_flag, user_id) VALUES (?, ?, ?)");
    $stmt->execute([mb_substr($action, 0, 255), $anomaly ? 1 : 0, $user_id]);
}

// Handles the mobile-number and password form shared by profile.php and edit_user.php.
// Returns [message, error]. $actor_id is the user doing the change (for the log).
function handle_account_post(PDO $pdo, $user_id, $actor_id, array $post) {
    $who = $user_id == $actor_id ? 'own' : "user #$user_id's";
    if (isset($post['add_mobile'])) {
        $mobile = trim($post['mobile'] ?? '');
        if (!valid_mobile($mobile)) return ['', 'Enter a valid mobile number (digits only).'];
        if (mobile_taken($pdo, $mobile)) return ['', 'This mobile number already belongs to another user.'];
        $pdo->prepare("INSERT IGNORE INTO mobile (user_id, mobile_no) VALUES (?, ?)")->execute([$user_id, $mobile]);
        log_action($pdo, $actor_id, "Added a mobile number to $who account");
        return ['Mobile number added.', ''];
    }
    if (isset($post['remove_mobile'])) {
        if (count(mobiles_of($pdo, $user_id)) <= 1) return ['', 'Keep at least one mobile number.'];
        $pdo->prepare("DELETE FROM mobile WHERE user_id = ? AND mobile_no = ?")->execute([$user_id, $post['remove_mobile']]);
        log_action($pdo, $actor_id, "Removed a mobile number from $who account");
        return ['Mobile number removed.', ''];
    }
    if (isset($post['change_password'])) {
        $password = $post['password'] ?? '';
        if (strlen($password) < 6) return ['', 'The password must be at least 6 characters.'];
        $pdo->prepare("UPDATE `user` SET password = ? WHERE user_id = ?")->execute([password_hash($password, PASSWORD_DEFAULT), $user_id]);
        log_action($pdo, $actor_id, "Changed the password of $who account");
        return ['Password changed.', ''];
    }
    return ['', ''];
}

function mobiles_of(PDO $pdo, $user_id) {
    $stmt = $pdo->prepare("SELECT mobile_no FROM mobile WHERE user_id = ? ORDER BY mobile_no");
    $stmt->execute([$user_id]);
    return $stmt->fetchAll(PDO::FETCH_COLUMN);
}
?>
