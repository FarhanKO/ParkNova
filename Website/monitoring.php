<?php
require 'auth.php';
require_login('admin');
require 'db.php';

// Fetch the team: every Admin, with the parking areas they manage
$team = $pdo->query("
    SELECT a.user_id,
           (SELECT GROUP_CONCAT(mobile_no SEPARATOR ', ') FROM mobile m WHERE m.user_id = a.user_id) AS mobiles,
           (SELECT GROUP_CONCAT(zone_name ORDER BY zone_name SEPARATOR ', ') FROM parking_area p WHERE p.admin_id = a.user_id) AS zones
    FROM admin a
    ORDER BY a.user_id
")->fetchAll();

// Fetch Logs (newest first). The schema has no timestamp, so the Log ID gives the order.
$logs = $pdo->query("
    SELECT l.log_id, l.actions, l.anomaly_flag, u.user_id, u.user_type
    FROM sys_act_log l
    JOIN `user` u ON l.user_id = u.user_id
    ORDER BY l.log_id DESC
    LIMIT 50
")->fetchAll();
$anomalies = $pdo->query("SELECT COUNT(*) FROM sys_act_log WHERE anomaly_flag = 1")->fetchColumn();
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>System Monitoring - Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
    <nav class="bg-blue-600 text-white p-4 flex justify-between items-center shadow-lg">
        <h1 class="text-xl font-bold">System Monitoring</h1>
        <a href="admin_dashboard.php" class="text-sm border border-white px-3 py-1 rounded hover:bg-white hover:text-blue-600 transition">Back to Dashboard</a>
    </nav>

    <div class="container mx-auto p-6 space-y-8">
        <!-- Team Status Section -->
        <div class="bg-white rounded-lg shadow overflow-hidden">
            <div class="p-4 border-b bg-gray-50">
                <h2 class="text-lg font-bold text-gray-800">Admin Team</h2>
                <p class="text-sm text-gray-500">The admins and the parking areas they manage.</p>
            </div>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-4 p-4">
                <?php foreach($team as $member): ?>
                    <div class="border rounded-xl p-4 flex items-center gap-4 bg-gray-50">
                        <div class="w-12 h-12 rounded-full bg-blue-100 flex items-center justify-center text-blue-600 font-bold">
                            #<?php echo (int)$member['user_id']; ?>
                        </div>
                        <div class="flex-1 min-w-0">
                            <h3 class="font-bold text-gray-900 truncate">Admin #<?php echo (int)$member['user_id']; ?></h3>
                            <p class="text-xs text-gray-500 truncate"><?php echo htmlspecialchars($member['mobiles'] ?? '-'); ?></p>
                            <p class="text-xs text-gray-500 truncate">Manages: <?php echo htmlspecialchars($member['zones'] ?? 'no zones'); ?></p>
                        </div>
                    </div>
                <?php endforeach; ?>
            </div>
        </div>

        <!-- Activity Logs Section -->
        <div class="bg-white rounded-lg shadow overflow-hidden">
            <div class="p-4 border-b bg-gray-50 flex justify-between items-center">
                <div>
                    <h2 class="text-lg font-bold text-gray-800">Global Activity Logs</h2>
                    <p class="text-sm text-gray-500">The 50 most recent user actions.</p>
                </div>
                <span class="text-sm font-bold px-3 py-1 rounded <?php echo $anomalies ? 'bg-red-100 text-red-700' : 'bg-green-100 text-green-700'; ?>"><?php echo (int)$anomalies; ?> anomalies flagged</span>
            </div>

            <div class="divide-y max-h-[500px] overflow-y-auto">
                <?php foreach($logs as $log): ?>
                <div class="p-4 flex items-start gap-4 <?php echo $log['anomaly_flag'] ? 'bg-red-50' : 'hover:bg-gray-50'; ?>">
                    <div class="mt-1">
                        <span class="bg-gray-100 text-gray-600 text-[10px] uppercase font-bold px-1.5 py-0.5 rounded"><?php echo htmlspecialchars($log['user_type']); ?></span>
                    </div>
                    <div class="flex-1">
                        <p class="text-sm">
                            <span class="font-bold text-gray-900">#<?php echo (int)$log['user_id']; ?></span>
                            <span class="text-gray-600"><?php echo htmlspecialchars($log['actions']); ?></span>
                            <?php if($log['anomaly_flag']): ?><span class="ml-2 text-[10px] uppercase font-black text-red-600">Anomaly</span><?php endif; ?>
                        </p>
                    </div>
                    <div class="text-xs text-gray-400 whitespace-nowrap">
                        Log <?php echo (int)$log['log_id']; ?>
                    </div>
                </div>
                <?php endforeach; ?>

                <?php if(empty($logs)): ?>
                    <div class="p-10 text-center text-gray-500 italic">No activity recorded yet.</div>
                <?php endif; ?>
            </div>
        </div>
    </div>
</body>
</html>
