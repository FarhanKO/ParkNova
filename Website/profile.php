<?php
require 'auth.php';
require_login();
require 'db.php';

$user_id = $_SESSION['user_id'];

[$msg, $error] = $_SERVER['REQUEST_METHOD'] == 'POST'
    ? handle_account_post($pdo, $user_id, $user_id, $_POST)
    : ['', ''];
$mobiles = mobiles_of($pdo, $user_id);

$stmt = $pdo->prepare("SELECT u.user_id, u.user_type, a.activity_frequency FROM `user` u JOIN v_user_activity a ON a.user_id = u.user_id WHERE u.user_id = ?");
$stmt->execute([$user_id]);
$user = $stmt->fetch();

// Customers: their vehicles with the derived penalty and risk scores
$vehicles = [];
if ($user['user_type'] == 'Customer') {
    $stmt = $pdo->prepare("
        SELECT v.license_plate, v.vehicle_type, v.access_status, c.cat_type, s.penalty_score, s.risk_score
        FROM vehicles v
        JOIN v_vehicle_scores s ON s.license_plate = v.license_plate
        LEFT JOIN vehicle_category c ON c.cat_id = v.cat_id
        WHERE v.user_id = ?
        ORDER BY v.license_plate
    ");
    $stmt->execute([$user_id]);
    $vehicles = $stmt->fetchAll();
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Profile - Smart Parking</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            darkMode: 'class',
            theme: {
                extend: {
                    colors: {
                        vibrant: {
                            light: '#8b5cf6',
                            DEFAULT: '#6d28d9',
                            dark: '#4c1d95',
                        }
                    }
                }
            }
        }
    </script>
    <script>
        if (localStorage.theme === 'dark' || (!('theme' in localStorage) && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
            document.documentElement.classList.add('dark')
        } else {
            document.documentElement.classList.remove('dark')
        }
    </script>
</head>
<body class="bg-gray-50 dark:bg-gray-900 transition-colors duration-300 min-h-screen">
    <nav class="bg-gradient-to-r from-indigo-600 via-purple-600 to-pink-600 text-white p-4 flex justify-between items-center shadow-xl">
        <h1 class="text-xl font-black italic tracking-tighter">PARK<span class="text-yellow-300">PRO</span></h1>
        <div class="flex items-center gap-4">
            <button onclick="toggleTheme()" class="p-2 rounded-full hover:bg-white/20 transition-all active:scale-90" title="Toggle Dark/Light Mode">
                <svg id="theme-btn-dark" class="w-6 h-6 hidden dark:block" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 3v1m0 16v1m9-9h-1M4 12H3m15.364-6.364l-.707.707M6.343 17.657l-.707.707m12.728 0l-.707-.707M6.343 6.343l-.707-.707m12.728 12.728L5.123 5.123z"></path></svg>
                <svg id="theme-btn-light" class="w-6 h-6 block dark:hidden" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M20.354 15.354A9 9 0 018.646 3.646 9.003 9.003 0 0012 21a9.003 9.003 0 008.354-5.646z"></path></svg>
            </button>
            <a href="<?php echo $_SESSION['role'] == 'admin' ? 'admin_dashboard.php' : 'customer_dashboard.php'; ?>" 
               class="bg-white/20 hover:bg-white/30 backdrop-blur-md px-4 py-1.5 rounded-full text-sm font-bold transition-all transform hover:scale-105">
               Dashboard
            </a>
        </div>
    </nav>

    <div class="container mx-auto p-6 max-w-2xl">
        <div class="bg-white dark:bg-gray-800 rounded-3xl shadow-2xl overflow-hidden animate-in fade-in zoom-in duration-500">
            <div class="bg-gradient-to-br from-indigo-600 via-purple-600 to-pink-600 p-8 text-white relative">
                <div class="flex items-center gap-6">
                    <div class="w-24 h-24 rounded-2xl bg-white/20 backdrop-blur-lg flex items-center justify-center text-3xl font-black shadow-inner ring-4 ring-white/10">
                        #<?php echo (int)$user['user_id']; ?>
                    </div>
                    <div>
                        <h2 class="text-3xl font-black tracking-tight"><?php echo htmlspecialchars(user_label($user['user_type'], $user['user_id'])); ?></h2>
                        <p class="opacity-80 font-medium"><?php echo (int)$user['activity_frequency']; ?> recorded actions</p>
                        <span class="inline-block mt-3 px-3 py-1 bg-yellow-400 text-indigo-900 rounded-lg text-[10px] uppercase font-black tracking-widest shadow-lg"><?php echo htmlspecialchars($user['user_type']); ?></span>
                    </div>
                </div>
            </div>

            <div class="p-8">
                <?php if($msg): ?>
                    <div class="bg-green-100 dark:bg-green-900/30 text-green-700 dark:text-green-400 p-4 rounded-2xl mb-6 flex items-center gap-3 border border-green-200 dark:border-green-800 animate-bounce">
                        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="3" d="M5 13l4 4L19 7"></path></svg>
                        <span class="font-bold"><?php echo htmlspecialchars($msg); ?></span>
                    </div>
                <?php endif; ?>

                <?php if($error): ?>
                    <div class="bg-red-100 dark:bg-red-900/30 text-red-700 dark:text-red-400 p-4 rounded-2xl mb-6 border border-red-200 dark:border-red-800 font-bold">
                        <?php echo htmlspecialchars($error); ?>
                    </div>
                <?php endif; ?>

                <div class="space-y-8">
                    <div>
                        <label class="block text-xs font-black text-gray-400 dark:text-gray-500 uppercase tracking-widest mb-2 ml-1">Mobile Numbers (sign in with any of them)</label>
                        <ul class="mb-3 divide-y dark:divide-gray-700 rounded-2xl bg-gray-50 dark:bg-gray-900 dark:text-white">
                            <?php foreach($mobiles as $m): ?>
                            <li class="flex justify-between items-center p-4">
                                <span class="font-bold"><?php echo htmlspecialchars($m); ?></span>
                                <form method="POST"><button type="submit" name="remove_mobile" value="<?php echo htmlspecialchars($m); ?>" class="text-red-500 text-xs font-bold uppercase hover:underline">Remove</button></form>
                            </li>
                            <?php endforeach; ?>
                        </ul>
                        <form method="POST" class="flex gap-3">
                            <input type="text" name="mobile" placeholder="Add a mobile number" required class="flex-1 p-4 bg-gray-50 dark:bg-gray-900 border-2 border-transparent focus:border-indigo-500 dark:text-white rounded-2xl focus:outline-none transition-all shadow-inner">
                            <button type="submit" name="add_mobile" class="bg-gradient-to-r from-indigo-600 via-purple-600 to-pink-600 text-white font-black px-6 rounded-2xl shadow-xl uppercase tracking-widest text-sm">Add</button>
                        </form>
                    </div>

                    <div>
                        <label class="block text-xs font-black text-gray-400 dark:text-gray-500 uppercase tracking-widest mb-2 ml-1">Change Password</label>
                        <form method="POST" class="flex gap-3">
                            <input type="password" name="password" placeholder="New password" required minlength="6" class="flex-1 p-4 bg-gray-50 dark:bg-gray-900 border-2 border-transparent focus:border-indigo-500 dark:text-white rounded-2xl focus:outline-none transition-all shadow-inner">
                            <button type="submit" name="change_password" class="bg-gradient-to-r from-indigo-600 via-purple-600 to-pink-600 text-white font-black px-6 rounded-2xl shadow-xl uppercase tracking-widest text-sm">Save</button>
                        </form>
                    </div>

                    <?php if($user['user_type'] == 'Customer'): ?>
                    <div>
                        <label class="block text-xs font-black text-gray-400 dark:text-gray-500 uppercase tracking-widest mb-2 ml-1">My Vehicles</label>
                        <ul class="divide-y dark:divide-gray-700 rounded-2xl bg-gray-50 dark:bg-gray-900 dark:text-white">
                            <?php foreach($vehicles as $v): ?>
                            <li class="p-4 flex justify-between items-center">
                                <div>
                                    <p class="font-black tracking-wider"><?php echo htmlspecialchars($v['license_plate']); ?></p>
                                    <p class="text-xs text-gray-400"><?php echo htmlspecialchars(($v['cat_type'] ?? 'No category') . ' · ' . $v['vehicle_type'] . ' · Penalty ' . $v['penalty_score'] . ' · Risk ' . $v['risk_score']); ?></p>
                                </div>
                                <span class="text-[10px] uppercase font-black px-2 py-1 rounded <?php echo $v['access_status'] == 'Blocked' ? 'bg-red-100 text-red-600' : 'bg-green-100 text-green-700'; ?>"><?php echo htmlspecialchars($v['access_status']); ?></span>
                            </li>
                            <?php endforeach; ?>
                            <?php if(empty($vehicles)): ?>
                                <li class="p-4 text-gray-400 italic text-sm">No vehicles yet. A vehicle is added the first time you book a slot with it.</li>
                            <?php endif; ?>
                        </ul>
                    </div>
                    <?php endif; ?>
                </div>
            </div>
        </div>
    </div>

    <script>
        function toggleTheme() {
            if (document.documentElement.classList.contains('dark')) {
                document.documentElement.classList.remove('dark')
                localStorage.theme = 'light'
            } else {
                document.documentElement.classList.add('dark')
                localStorage.theme = 'dark'
            }
        }
    </script>
</body>
</html>
