-- =====================================================================
--  ParkNova: Smart Parking Management System
--  CSE370 Lab 08 / Project Milestone 1 - Database implementation
--  Target: MariaDB 10.4+ (XAMPP)  /  MySQL 8.0+
--
--  Built from the mapped schema diagram ("Schema Diagram" folder).
--  Every table and column below matches a box/cell in that diagram:
--    EER entity / relationship            -> table here
--    User (superclass)                    -> user
--    Admin, Customer (disjoint subclasses) -> admin, customer
--    Vehicle Category                     -> vehicle_category
--    Vehicles (+ V_ subclasses as type)   -> vehicles
--    Parking Area                         -> parking_area
--    Parking Slot (weak, merged Session)  -> parking_slot
--    Payment                              -> payment
--    Blacklist                            -> blacklist
--    Violations                           -> violations
--    Includes, Listed (relationships)     -> includes, listed  (3NF split)
--    Review                               -> review
--    SYS ACT Log                          -> sys_act_log
--    Mobile No      (multivalued)         -> mobile
--    Suggestions    (multivalued)         -> suggest
--    Extra fee      (multivalued)         -> additional_fee
--    Reason         (multivalued)         -> cause
--  Derived (dashed) attributes are not stored; they are calculated in
--  the views at the end (Duration, Final fee, Penalty Score, ...).
--
--  Running this file DROPS and re-creates the `parknova` database.
-- =====================================================================

DROP DATABASE IF EXISTS parknova;
CREATE DATABASE parknova CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE parknova;

-- ---------------------------------------------------------------------
-- User (superclass) and its two disjoint subclasses
-- ---------------------------------------------------------------------
CREATE TABLE `user` (
    user_id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
    password    VARCHAR(255) NOT NULL,
    user_type   ENUM('Admin', 'Customer') NOT NULL,
    PRIMARY KEY (user_id)
) ENGINE = InnoDB;

CREATE TABLE admin (
    user_id     INT UNSIGNED NOT NULL,
    PRIMARY KEY (user_id),
    CONSTRAINT fk_admin_user FOREIGN KEY (user_id)
        REFERENCES `user` (user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE customer (
    user_id     INT UNSIGNED NOT NULL,
    PRIMARY KEY (user_id),
    CONSTRAINT fk_customer_user FOREIGN KEY (user_id)
        REFERENCES `user` (user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Mobile No is multivalued -> its own table
CREATE TABLE mobile (
    user_id     INT UNSIGNED NOT NULL,
    mobile_no   VARCHAR(15)  NOT NULL,
    PRIMARY KEY (user_id, mobile_no),
    CONSTRAINT fk_mobile_user FOREIGN KEY (user_id)
        REFERENCES `user` (user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Vehicles
-- ---------------------------------------------------------------------
CREATE TABLE vehicle_category (
    cat_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    cat_type    VARCHAR(50)  NOT NULL,
    PRIMARY KEY (cat_id),
    UNIQUE KEY uq_cat_type (cat_type)
) ENGINE = InnoDB;

-- Customer --Access(1:N)--> Vehicles   : user_id (every vehicle has an owner)
-- Vehicles --Category(N:1)--> Category : cat_id
-- V_Standard / V_Emergency / V_VIP      : vehicle_type
CREATE TABLE vehicles (
    license_plate VARCHAR(20)  NOT NULL,
    reg_status    ENUM('Registered', 'Unregistered') NOT NULL DEFAULT 'Registered',
    access_status ENUM('Allowed', 'Blocked')         NOT NULL DEFAULT 'Allowed',
    vehicle_type  ENUM('Standard', 'Emergency', 'VIP') NOT NULL DEFAULT 'Standard',
    user_id       INT UNSIGNED NOT NULL,
    cat_id        INT UNSIGNED NULL,
    PRIMARY KEY (license_plate),
    CONSTRAINT fk_vehicles_customer FOREIGN KEY (user_id)
        REFERENCES customer (user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_vehicles_category FOREIGN KEY (cat_id)
        REFERENCES vehicle_category (cat_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Parking Area and Parking Slot (Session merged into Parking Slot)
-- ---------------------------------------------------------------------
-- Admin --Manages(1:N)--> Parking Area : admin_id
CREATE TABLE parking_area (
    zone_id     VARCHAR(10)  NOT NULL,
    zone_name   VARCHAR(50)  NOT NULL,
    capacity    INT UNSIGNED NOT NULL,
    admin_id    INT UNSIGNED NULL,
    PRIMARY KEY (zone_id),
    CONSTRAINT fk_area_admin FOREIGN KEY (admin_id)
        REFERENCES admin (user_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Weak entity: key = owner key (zone_id) + partial key (slot_id)
-- Parking Area --Indicates--> Parking Slot      : zone_id (identifying)
-- Vehicle Category --Catalog(1:N)--> Slot       : cat_id
-- Vehicles --Assign(1:1)--> Parking Slot        : license_plate (UNIQUE)
-- S_Standard / S_Emergency / S_VIP              : slot_type
CREATE TABLE parking_slot (
    zone_id       VARCHAR(10)  NOT NULL,
    slot_id       VARCHAR(10)  NOT NULL,
    floor_level   TINYINT      NOT NULL DEFAULT 0,
    occupancy     ENUM('Free', 'Occupied') NOT NULL DEFAULT 'Free',
    slot_type     ENUM('Standard', 'Emergency', 'VIP') NOT NULL DEFAULT 'Standard',
    entry_time    DATETIME     NULL,
    exit_time     DATETIME     NULL,
    cat_id        INT UNSIGNED NOT NULL,
    license_plate VARCHAR(20)  NULL,
    PRIMARY KEY (zone_id, slot_id),
    UNIQUE KEY uq_slot_vehicle (license_plate),
    CONSTRAINT fk_slot_area FOREIGN KEY (zone_id)
        REFERENCES parking_area (zone_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_slot_category FOREIGN KEY (cat_id)
        REFERENCES vehicle_category (cat_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_slot_vehicle FOREIGN KEY (license_plate)
        REFERENCES vehicles (license_plate) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_slot_times CHECK (exit_time IS NULL OR entry_time IS NULL OR exit_time >= entry_time)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Payment
-- ---------------------------------------------------------------------
-- Parking Slot --Generates(1:N)--> Payment : (zone_id, slot_id)
CREATE TABLE payment (
    slip_id           INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    base_rate         DECIMAL(10,2) NOT NULL,
    demand_multiply   DECIMAL(4,2)  NOT NULL DEFAULT 1.00,
    v_type_multiply   DECIMAL(4,2)  NOT NULL DEFAULT 1.00,
    peak_hour_charge  DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    loyalty_discount  DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    vat               DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    zone_id           VARCHAR(10)   NOT NULL,
    slot_id           VARCHAR(10)   NOT NULL,
    PRIMARY KEY (slip_id),
    CONSTRAINT fk_payment_slot FOREIGN KEY (zone_id, slot_id)
        REFERENCES parking_slot (zone_id, slot_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_payment_amounts CHECK (base_rate >= 0 AND demand_multiply > 0 AND v_type_multiply > 0
        AND peak_hour_charge >= 0 AND loyalty_discount >= 0 AND vat >= 0)
) ENGINE = InnoDB;

-- Suggestions (multivalued)
CREATE TABLE suggest (
    slip_id      INT UNSIGNED NOT NULL,
    suggestions  VARCHAR(255) NOT NULL,
    PRIMARY KEY (slip_id, suggestions),
    CONSTRAINT fk_suggest_payment FOREIGN KEY (slip_id)
        REFERENCES payment (slip_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Extra fee (multivalued)
CREATE TABLE additional_fee (
    slip_id      INT UNSIGNED  NOT NULL,
    extra_fee    DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (slip_id, extra_fee),
    CONSTRAINT fk_fee_payment FOREIGN KEY (slip_id)
        REFERENCES payment (slip_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_extra_fee CHECK (extra_fee >= 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Blacklist and Violations
-- ---------------------------------------------------------------------
CREATE TABLE blacklist (
    blacklist_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    date_added   DATE         NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (blacklist_id)
) ENGINE = InnoDB;

-- Reason (multivalued)
CREATE TABLE cause (
    blacklist_id INT UNSIGNED NOT NULL,
    reason       VARCHAR(255) NOT NULL,
    PRIMARY KEY (blacklist_id, reason),
    CONSTRAINT fk_cause_blacklist FOREIGN KEY (blacklist_id)
        REFERENCES blacklist (blacklist_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Vehicles --Commits(1:N)--> Violations : license_plate
-- 3NF (Task 4): slip_id -> license_plate and blacklist_id -> license_plate were
-- transitive dependencies, so Includes and Listed are separate relations.
CREATE TABLE violations (
    violation_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    violation_type VARCHAR(50)  NOT NULL,
    license_plate  VARCHAR(20)  NOT NULL,
    PRIMARY KEY (violation_id),
    CONSTRAINT fk_violation_vehicle FOREIGN KEY (license_plate)
        REFERENCES vehicles (license_plate) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Violations --Includes(N:1)--> Payment : a violation charged on a payment slip
CREATE TABLE includes (
    violation_id   INT UNSIGNED NOT NULL,
    slip_id        INT UNSIGNED NOT NULL,
    PRIMARY KEY (violation_id),
    CONSTRAINT fk_includes_violation FOREIGN KEY (violation_id)
        REFERENCES violations (violation_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_includes_payment FOREIGN KEY (slip_id)
        REFERENCES payment (slip_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Violations --Listed(N:1)--> Blacklist : a violation that put the vehicle on the blacklist
CREATE TABLE listed (
    violation_id   INT UNSIGNED NOT NULL,
    blacklist_id   INT UNSIGNED NOT NULL,
    PRIMARY KEY (violation_id),
    CONSTRAINT fk_listed_violation FOREIGN KEY (violation_id)
        REFERENCES violations (violation_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_listed_blacklist FOREIGN KEY (blacklist_id)
        REFERENCES blacklist (blacklist_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Review and System Activity Log
-- ---------------------------------------------------------------------
-- Customer --Submit(1:N)--> Review : user_id
CREATE TABLE review (
    review_id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `text`        TEXT         NULL,
    submit_date   DATE         NOT NULL DEFAULT (CURRENT_DATE),
    rating_score  TINYINT UNSIGNED NOT NULL,
    user_id       INT UNSIGNED NOT NULL,
    PRIMARY KEY (review_id),
    CONSTRAINT fk_review_customer FOREIGN KEY (user_id)
        REFERENCES customer (user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_rating CHECK (rating_score BETWEEN 1 AND 5)
) ENGINE = InnoDB;

-- User --have(1:N)--> SYS ACT Log : user_id
CREATE TABLE sys_act_log (
    log_id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
    actions       VARCHAR(255) NOT NULL,
    anomaly_flag  BOOLEAN      NOT NULL DEFAULT FALSE,
    user_id       INT UNSIGNED NOT NULL,
    PRIMARY KEY (log_id),
    CONSTRAINT fk_log_user FOREIGN KEY (user_id)
        REFERENCES `user` (user_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB;

-- =====================================================================
--  Blacklist rule (from the EER note):
--  A blacklisted vehicle has Access Status = Blocked and cannot be
--  assigned a Parking Slot, so it cannot use the parking.
-- =====================================================================
DELIMITER $$

-- When a violation is Listed in the Blacklist, block that vehicle.
CREATE TRIGGER trg_listed_block_ins
AFTER INSERT ON listed
FOR EACH ROW
BEGIN
    UPDATE vehicles SET access_status = 'Blocked'
    WHERE license_plate = (SELECT license_plate FROM violations
                           WHERE violation_id = NEW.violation_id);
END$$

CREATE TRIGGER trg_listed_block_upd
AFTER UPDATE ON listed
FOR EACH ROW
BEGIN
    UPDATE vehicles SET access_status = 'Blocked'
    WHERE license_plate = (SELECT license_plate FROM violations
                           WHERE violation_id = NEW.violation_id);
END$$

-- A blocked vehicle can never be put into a slot.
CREATE TRIGGER trg_slot_block_ins
BEFORE INSERT ON parking_slot
FOR EACH ROW
BEGIN
    IF NEW.license_plate IS NOT NULL AND
       (SELECT access_status FROM vehicles WHERE license_plate = NEW.license_plate) = 'Blocked' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Entry denied: this vehicle is blacklisted (Access Status = Blocked).';
    END IF;
END$$

CREATE TRIGGER trg_slot_block_upd
BEFORE UPDATE ON parking_slot
FOR EACH ROW
BEGIN
    IF NEW.license_plate IS NOT NULL
       AND NOT (NEW.license_plate <=> OLD.license_plate)
       AND (SELECT access_status FROM vehicles WHERE license_plate = NEW.license_plate) = 'Blocked' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Entry denied: this vehicle is blacklisted (Access Status = Blocked).';
    END IF;
END$$

DELIMITER ;

-- =====================================================================
--  Derived attributes (dashed ovals in the EER) as views
-- =====================================================================

-- Parking Slot.Duration (minutes between entry and exit / now)
CREATE VIEW v_slot_duration AS
SELECT zone_id, slot_id, license_plate, entry_time, exit_time,
       TIMESTAMPDIFF(MINUTE, entry_time, COALESCE(exit_time, NOW())) AS duration_minutes
FROM parking_slot
WHERE entry_time IS NOT NULL;

-- Payment.Final fee = base x multipliers + peak - discount + extra fees + VAT
CREATE VIEW v_payment_final_fee AS
SELECT p.slip_id, p.zone_id, p.slot_id,
       ROUND(p.base_rate * p.demand_multiply * p.v_type_multiply
             + p.peak_hour_charge - p.loyalty_discount
             + COALESCE((SELECT SUM(a.extra_fee) FROM additional_fee a WHERE a.slip_id = p.slip_id), 0)
             + p.vat, 2) AS final_fee
FROM payment p;

-- Vehicles.Penalty Score (10 points per violation) and Risk Score
CREATE VIEW v_vehicle_scores AS
SELECT v.license_plate, v.access_status,
       COUNT(vi.violation_id)                                  AS violation_count,
       COUNT(vi.violation_id) * 10                             AS penalty_score,
       CASE WHEN COUNT(vi.violation_id) >= 3 THEN 'High'
            WHEN COUNT(vi.violation_id) >= 1 THEN 'Medium'
            ELSE 'Low' END                                     AS risk_score
FROM vehicles v
LEFT JOIN violations vi ON vi.license_plate = v.license_plate
GROUP BY v.license_plate, v.access_status;

-- User.Activity Frequency (number of logged actions)
CREATE VIEW v_user_activity AS
SELECT u.user_id, u.user_type, COUNT(l.log_id) AS activity_frequency
FROM `user` u
LEFT JOIN sys_act_log l ON l.user_id = u.user_id
GROUP BY u.user_id, u.user_type;
