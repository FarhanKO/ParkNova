<?php
// Creates a first admin and customer when the parknova database has no admin yet
// (for example after running the schema without the sample data).
// The sample data (02_parknova_sample_data.sql) already has users 1-6, so this then does nothing.
require 'auth.php';
require 'db.php';
header('Content-Type: text/plain; charset=utf-8');

if ($pdo->query("SELECT COUNT(*) FROM admin")->fetchColumn() > 0) {
    echo "An admin already exists, so no users were created.\n";
    echo "Sample data logins: User ID 1 / admin123 (Admin), User ID 3 / rahim123 (Customer).\n";
    exit;
}

$users = [
    ['role' => 'Admin',    'mobile' => '01700000001', 'password' => 'admin123'],
    ['role' => 'Customer', 'mobile' => '01700000002', 'password' => 'cust1234'],
];

$pdo->beginTransaction();
foreach ($users as $u) {
    if (mobile_taken($pdo, $u['mobile'])) {
        echo "Mobile {$u['mobile']} is already in use. Skipping...\n";
        continue;
    }
    $id = create_user($pdo, $u['role'], $u['password'], $u['mobile']);
    echo "✓ {$u['role']} created: User ID $id or mobile {$u['mobile']}, password {$u['password']}\n";
}
$pdo->commit();
echo "\nAll users have been set up!\n";
?>
