-- =====================================================================
--  ParkNova sample data (optional). Run AFTER 01_parknova_schema.sql.
--  Demo passwords are stored as SHA-256 hashes, never as plain text.
-- =====================================================================
USE parknova;

-- Users: 1-2 are admins, 3-6 are customers
INSERT INTO `user` (user_id, password, user_type) VALUES
    (1, SHA2('admin123', 256),  'Admin'),
    (2, SHA2('admin456', 256),  'Admin'),
    (3, SHA2('rahim123', 256),  'Customer'),
    (4, SHA2('karim123', 256),  'Customer'),
    (5, SHA2('nadia123', 256),  'Customer'),
    (6, SHA2('tanvir123', 256), 'Customer');

INSERT INTO admin (user_id)    VALUES (1), (2);
INSERT INTO customer (user_id) VALUES (3), (4), (5), (6);

INSERT INTO mobile (user_id, mobile_no) VALUES
    (1, '01711000001'),
    (2, '01811000002'),
    (3, '01911000003'), (3, '01511000003'),
    (4, '01611000004'),
    (5, '01311000005'),
    (6, '01411000006');

INSERT INTO vehicle_category (cat_id, cat_type) VALUES
    (1, 'Car'), (2, 'Motorbike'), (3, 'Microbus');

INSERT INTO vehicles (license_plate, reg_status, access_status, vehicle_type, user_id, cat_id) VALUES
    ('DHA-GA-11-1111', 'Registered',   'Allowed', 'Standard',  3, 1),
    ('DHA-HA-22-2222', 'Registered',   'Allowed', 'VIP',       3, 1),
    ('DHA-LA-33-3333', 'Registered',   'Allowed', 'Standard',  4, 2),
    ('DHA-CHA-44-4444','Registered',   'Allowed', 'Emergency', 5, 3),
    ('DHA-KA-55-5555', 'Unregistered', 'Allowed', 'Standard',  6, 1);

INSERT INTO parking_area (zone_id, zone_name, capacity, admin_id) VALUES
    ('A', 'North Wing', 4, 1),
    ('B', 'South Wing', 3, 2);

INSERT INTO parking_slot (zone_id, slot_id, floor_level, occupancy, slot_type, entry_time, exit_time, cat_id, license_plate) VALUES
    ('A', 'A-01', 0, 'Occupied', 'Standard',  '2026-12-06 08:15:00', NULL,                  1, 'DHA-GA-11-1111'),
    ('A', 'A-02', 0, 'Occupied', 'VIP',       '2026-12-06 09:00:00', NULL,                  1, 'DHA-HA-22-2222'),
    ('A', 'A-03', 0, 'Free',     'Emergency', '2026-12-05 14:00:00', '2026-12-05 15:30:00', 3, NULL),
    ('A', 'A-04', 1, 'Free',     'Standard',  NULL,                  NULL,                  1, NULL),
    ('B', 'B-01', 1, 'Occupied', 'Standard',  '2026-12-06 10:20:00', NULL,                  2, 'DHA-LA-33-3333'),
    ('B', 'B-02', 1, 'Free',     'Standard',  '2026-12-05 09:00:00', '2026-12-05 13:45:00', 1, NULL),
    ('B', 'B-03', 1, 'Free',     'Standard',  NULL,                  NULL,                  2, NULL);

INSERT INTO payment (slip_id, base_rate, demand_multiply, v_type_multiply, peak_hour_charge, loyalty_discount, vat, zone_id, slot_id) VALUES
    (1, 60.00, 1.20, 1.50, 20.00, 0.00, 15.00, 'A', 'A-03'),
    (2, 80.00, 1.00, 1.00, 0.00, 10.00, 12.00, 'B', 'B-02'),
    (3, 50.00, 1.10, 1.00, 10.00, 5.00,  8.00, 'B', 'B-02');

INSERT INTO suggest (slip_id, suggestions) VALUES
    (1, 'Park before 9 AM to avoid the peak hour charge'),
    (2, 'You are 2 visits away from a loyalty discount'),
    (3, 'Monthly pass is cheaper for daily parking');

INSERT INTO additional_fee (slip_id, extra_fee) VALUES
    (1, 25.00),
    (3, 50.00);

INSERT INTO blacklist (blacklist_id, date_added) VALUES
    (1, '2026-12-01');

INSERT INTO cause (blacklist_id, reason) VALUES
    (1, 'Repeated overstay'),
    (1, 'Parking in a wrong slot');

INSERT INTO violations (violation_id, violation_type, license_plate) VALUES
    (1, 'Overstay',   'DHA-LA-33-3333'),
    (2, 'Overstay',   'DHA-KA-55-5555'),
    (3, 'Wrong slot', 'DHA-KA-55-5555'),
    (4, 'Overstay',   'DHA-KA-55-5555');

-- Violations charged on a payment slip
INSERT INTO includes (violation_id, slip_id) VALUES
    (1, 2),
    (2, 3),
    (3, 3);

-- Violations 3 and 4 put DHA-KA-55-5555 on the Blacklist.
-- The trigger then sets that vehicle's access_status to 'Blocked'.
INSERT INTO listed (violation_id, blacklist_id) VALUES
    (3, 1),
    (4, 1);

INSERT INTO review (review_id, `text`, submit_date, rating_score, user_id) VALUES
    (1, 'Easy to find a slot and the slip was clear.', '2026-12-05', 5, 3),
    (2, 'Exit gate was slow during peak hour.',        '2026-12-05', 3, 4),
    (3, 'Good service for my emergency vehicle.',      '2026-12-06', 4, 5);

INSERT INTO sys_act_log (log_id, actions, anomaly_flag, user_id) VALUES
    (1, 'Admin login',                                   FALSE, 1),
    (2, 'Changed base rate of zone A from 50 to 60',     FALSE, 1),
    (3, 'Customer login',                                FALSE, 3),
    (4, 'Vehicle DHA-GA-11-1111 assigned to slot A-01',  FALSE, 3),
    (5, '3 failed login attempts',                       TRUE,  6),
    (6, 'Entry attempt by blacklisted vehicle DHA-KA-55-5555', TRUE, 6);
