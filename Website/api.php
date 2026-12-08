<?php
/**
 * ParkNova JSON API
 * Works with all 18 tables of the `parknova` database and its 4 views for derived attributes.
 */

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, GET");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'db.php';
$conn = $pdo;

$tables = ['user', 'admin', 'customer', 'mobile', 'vehicle_category', 'vehicles', 'parking_area',
           'parking_slot', 'payment', 'suggest', 'additional_fee', 'blacklist', 'cause',
           'violations', 'includes', 'listed', 'review', 'sys_act_log'];
$views  = ['v_slot_duration', 'v_payment_final_fee', 'v_vehicle_scores', 'v_user_activity'];

$action = isset($_GET['action']) ? $_GET['action'] : (isset($_POST['action']) ? $_POST['action'] : '');

try {
    switch($action) {
        case 'get_all_data':
            $data = [];
            foreach ($tables as $t) {
                $rows = $conn->query("SELECT * FROM `$t`")->fetchAll(PDO::FETCH_ASSOC);
                if ($t === 'user') {
                    // never send password hashes
                    foreach ($rows as &$r) { unset($r['password']); }
                    unset($r);
                }
                $data[$t] = $rows;
            }
            foreach ($views as $v) {
                $data[$v] = $conn->query("SELECT * FROM `$v`")->fetchAll(PDO::FETCH_ASSOC);
            }

            echo json_encode([
                "success" => true,
                "message" => "Successfully fetched data from all 18 tables and 4 views.",
                "data" => $data
            ]);
            break;

        case 'simulate_parking_flow':
            // Simulates a complete vehicle lifecycle, touching every table
            $conn->beginTransaction();
            $n = rand(1000, 9999);

            // 1-4. User, Customer (subclass), Mobile (multivalued) and an Admin to manage the area
            $conn->prepare("INSERT INTO `user` (password, user_type) VALUES (?, 'Customer')")->execute([password_hash("demo$n", PASSWORD_DEFAULT)]);
            $userId = (int)$conn->lastInsertId();
            $conn->prepare("INSERT INTO customer (user_id) VALUES (?)")->execute([$userId]);
            $conn->prepare("INSERT INTO mobile (user_id, mobile_no) VALUES (?, ?)")->execute([$userId, "0190000$n"]);
            $adminId = $conn->query("SELECT user_id FROM admin ORDER BY user_id LIMIT 1")->fetchColumn();
            if (!$adminId) {
                $conn->prepare("INSERT INTO `user` (password, user_type) VALUES (?, 'Admin')")->execute([password_hash("admin$n", PASSWORD_DEFAULT)]);
                $adminId = (int)$conn->lastInsertId();
                $conn->prepare("INSERT INTO admin (user_id) VALUES (?)")->execute([$adminId]);
            }

            // 5. Vehicle_Category
            $conn->exec("INSERT IGNORE INTO vehicle_category (cat_type) VALUES ('SUV')");
            $catId = $conn->query("SELECT cat_id FROM vehicle_category WHERE cat_type = 'SUV'")->fetchColumn();

            // 6. Parking_Area (managed by an admin)
            $zoneId = "Z$n";
            $conn->prepare("INSERT INTO parking_area (zone_id, zone_name, capacity, admin_id) VALUES (?, 'Premium Zone', 10, ?)")->execute([$zoneId, $adminId]);

            // 7. Vehicles (owned by the customer)
            $licensePlate = "XYZ-$n";
            $conn->prepare("INSERT INTO vehicles (license_plate, vehicle_type, user_id, cat_id) VALUES (?, 'VIP', ?, ?)")->execute([$licensePlate, $userId, $catId]);

            // 8. Parking_Slot: the vehicle parks, then leaves
            $conn->prepare("INSERT INTO parking_slot (zone_id, slot_id, floor_level, occupancy, slot_type, entry_time, cat_id, license_plate) VALUES (?, 'S-01', 1, 'Occupied', 'VIP', NOW() - INTERVAL 2 HOUR, ?, ?)")->execute([$zoneId, $catId, $licensePlate]);
            $conn->prepare("UPDATE parking_slot SET exit_time = NOW(), occupancy = 'Free', license_plate = NULL WHERE zone_id = ? AND slot_id = 'S-01'")->execute([$zoneId]);

            // 9-11. Payment for the slot, with a Suggestion and an Additional Fee (multivalued)
            $conn->prepare("INSERT INTO payment (base_rate, demand_multiply, v_type_multiply, peak_hour_charge, loyalty_discount, vat, zone_id, slot_id) VALUES (100, 1.2, 1.5, 20, 0, 15, ?, 'S-01')")->execute([$zoneId]);
            $slipId = (int)$conn->lastInsertId();
            $conn->prepare("INSERT INTO suggest (slip_id, suggestions) VALUES (?, 'Try parking during off-peak hours to save 15%')")->execute([$slipId]);
            $conn->prepare("INSERT INTO additional_fee (slip_id, extra_fee) VALUES (?, 25)")->execute([$slipId]);

            // 12-13. Violations, charged on the payment slip (Includes)
            $conn->prepare("INSERT INTO violations (violation_type, license_plate) VALUES ('Speeding', ?)")->execute([$licensePlate]);
            $violationId = (int)$conn->lastInsertId();
            $conn->prepare("INSERT INTO includes (violation_id, slip_id) VALUES (?, ?)")->execute([$violationId, $slipId]);

            // 14-16. Blacklist with its Cause, and the violation Listed on it (the trigger blocks the vehicle)
            $conn->exec("INSERT INTO blacklist (date_added) VALUES (CURRENT_DATE)");
            $blacklistId = (int)$conn->lastInsertId();
            $conn->prepare("INSERT INTO cause (blacklist_id, reason) VALUES (?, 'Reckless driving inside the parking area')")->execute([$blacklistId]);
            $conn->prepare("INSERT INTO listed (violation_id, blacklist_id) VALUES (?, ?)")->execute([$violationId, $blacklistId]);

            // 17. Review
            $conn->prepare("INSERT INTO review (`text`, rating_score, user_id) VALUES ('Great spot, but I was flagged for speeding!', 3, ?)")->execute([$userId]);

            // 18. SYS_ACT_Log
            $conn->prepare("INSERT INTO sys_act_log (actions, anomaly_flag, user_id) VALUES (?, TRUE, ?)")->execute(["Simulated parking flow for vehicle $licensePlate", $userId]);

            $status = $conn->prepare("SELECT access_status FROM vehicles WHERE license_plate = ?");
            $status->execute([$licensePlate]);
            $fee = $conn->prepare("SELECT final_fee FROM v_payment_final_fee WHERE slip_id = ?");
            $fee->execute([$slipId]);

            $conn->commit();

            echo json_encode([
                "success" => true,
                "message" => "Simulated end-to-end flow successfully.",
                "details" => "Wrote to all 18 tables. Vehicle $licensePlate is now " . $status->fetchColumn() . "; its final fee is " . $fee->fetchColumn() . "."
            ]);
            break;

        case 'get_dashboard_stats':
            // Currently parked vehicles: JOIN across several tables and views
            $query = "
                SELECT
                    d.license_plate,
                    d.zone_id,
                    d.slot_id,
                    c.cat_type,
                    d.entry_time,
                    d.exit_time,
                    d.duration_minutes,
                    sc.penalty_score,
                    sc.risk_score
                FROM v_slot_duration d
                LEFT JOIN vehicles v ON v.license_plate = d.license_plate
                LEFT JOIN vehicle_category c ON c.cat_id = v.cat_id
                LEFT JOIN v_vehicle_scores sc ON sc.license_plate = d.license_plate
                WHERE d.license_plate IS NOT NULL
                ORDER BY d.entry_time DESC LIMIT 10
            ";
            $stats = $conn->query($query)->fetchAll(PDO::FETCH_ASSOC);

            echo json_encode(["success" => true, "data" => $stats]);
            break;

        default:
            echo json_encode(["error" => "Invalid or missing 'action' parameter. Use ?action=get_all_data, ?action=get_dashboard_stats or ?action=simulate_parking_flow"]);
    }
} catch(Exception $e) {
    if($conn->inTransaction()) { $conn->rollBack(); }
    echo json_encode(["error" => "Transaction Failed: " . $e->getMessage()]);
}
?>
