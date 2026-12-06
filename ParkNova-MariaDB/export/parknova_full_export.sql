-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: 127.0.0.1    Database: parknova
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `parknova`
--

/*!40000 DROP DATABASE IF EXISTS `parknova`*/;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `parknova` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `parknova`;

--
-- Table structure for table `additional_fee`
--

DROP TABLE IF EXISTS `additional_fee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `additional_fee` (
  `slip_id` int(10) unsigned NOT NULL,
  `extra_fee` decimal(10,2) NOT NULL,
  PRIMARY KEY (`slip_id`,`extra_fee`),
  CONSTRAINT `fk_fee_payment` FOREIGN KEY (`slip_id`) REFERENCES `payment` (`slip_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_extra_fee` CHECK (`extra_fee` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `additional_fee`
--

LOCK TABLES `additional_fee` WRITE;
/*!40000 ALTER TABLE `additional_fee` DISABLE KEYS */;
INSERT INTO `additional_fee` VALUES (1,25.00),(3,50.00);
/*!40000 ALTER TABLE `additional_fee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `admin`
--

DROP TABLE IF EXISTS `admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `admin` (
  `user_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`user_id`),
  CONSTRAINT `fk_admin_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin`
--

LOCK TABLES `admin` WRITE;
/*!40000 ALTER TABLE `admin` DISABLE KEYS */;
INSERT INTO `admin` VALUES (1),(2);
/*!40000 ALTER TABLE `admin` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `blacklist`
--

DROP TABLE IF EXISTS `blacklist`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `blacklist` (
  `blacklist_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `date_added` date NOT NULL DEFAULT curdate(),
  PRIMARY KEY (`blacklist_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `blacklist`
--

LOCK TABLES `blacklist` WRITE;
/*!40000 ALTER TABLE `blacklist` DISABLE KEYS */;
INSERT INTO `blacklist` VALUES (1,'2026-12-01');
/*!40000 ALTER TABLE `blacklist` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cause`
--

DROP TABLE IF EXISTS `cause`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cause` (
  `blacklist_id` int(10) unsigned NOT NULL,
  `reason` varchar(255) NOT NULL,
  PRIMARY KEY (`blacklist_id`,`reason`),
  CONSTRAINT `fk_cause_blacklist` FOREIGN KEY (`blacklist_id`) REFERENCES `blacklist` (`blacklist_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cause`
--

LOCK TABLES `cause` WRITE;
/*!40000 ALTER TABLE `cause` DISABLE KEYS */;
INSERT INTO `cause` VALUES (1,'Parking in a wrong slot'),(1,'Repeated overstay');
/*!40000 ALTER TABLE `cause` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer`
--

DROP TABLE IF EXISTS `customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customer` (
  `user_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`user_id`),
  CONSTRAINT `fk_customer_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer`
--

LOCK TABLES `customer` WRITE;
/*!40000 ALTER TABLE `customer` DISABLE KEYS */;
INSERT INTO `customer` VALUES (3),(4),(5),(6);
/*!40000 ALTER TABLE `customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `includes`
--

DROP TABLE IF EXISTS `includes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `includes` (
  `violation_id` int(10) unsigned NOT NULL,
  `slip_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`violation_id`),
  KEY `fk_includes_payment` (`slip_id`),
  CONSTRAINT `fk_includes_payment` FOREIGN KEY (`slip_id`) REFERENCES `payment` (`slip_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_includes_violation` FOREIGN KEY (`violation_id`) REFERENCES `violations` (`violation_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `includes`
--

LOCK TABLES `includes` WRITE;
/*!40000 ALTER TABLE `includes` DISABLE KEYS */;
INSERT INTO `includes` VALUES (1,2),(2,3),(3,3);
/*!40000 ALTER TABLE `includes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `listed`
--

DROP TABLE IF EXISTS `listed`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `listed` (
  `violation_id` int(10) unsigned NOT NULL,
  `blacklist_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`violation_id`),
  KEY `fk_listed_blacklist` (`blacklist_id`),
  CONSTRAINT `fk_listed_blacklist` FOREIGN KEY (`blacklist_id`) REFERENCES `blacklist` (`blacklist_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_listed_violation` FOREIGN KEY (`violation_id`) REFERENCES `violations` (`violation_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `listed`
--

LOCK TABLES `listed` WRITE;
/*!40000 ALTER TABLE `listed` DISABLE KEYS */;
INSERT INTO `listed` VALUES (3,1),(4,1);
/*!40000 ALTER TABLE `listed` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_listed_block_ins
AFTER INSERT ON listed
FOR EACH ROW
BEGIN
    UPDATE vehicles SET access_status = 'Blocked'
    WHERE license_plate = (SELECT license_plate FROM violations
                           WHERE violation_id = NEW.violation_id);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_listed_block_upd
AFTER UPDATE ON listed
FOR EACH ROW
BEGIN
    UPDATE vehicles SET access_status = 'Blocked'
    WHERE license_plate = (SELECT license_plate FROM violations
                           WHERE violation_id = NEW.violation_id);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `mobile`
--

DROP TABLE IF EXISTS `mobile`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mobile` (
  `user_id` int(10) unsigned NOT NULL,
  `mobile_no` varchar(15) NOT NULL,
  PRIMARY KEY (`user_id`,`mobile_no`),
  CONSTRAINT `fk_mobile_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mobile`
--

LOCK TABLES `mobile` WRITE;
/*!40000 ALTER TABLE `mobile` DISABLE KEYS */;
INSERT INTO `mobile` VALUES (1,'01711000001'),(2,'01811000002'),(3,'01511000003'),(3,'01911000003'),(4,'01611000004'),(5,'01311000005'),(6,'01411000006');
/*!40000 ALTER TABLE `mobile` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `parking_area`
--

DROP TABLE IF EXISTS `parking_area`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `parking_area` (
  `zone_id` varchar(10) NOT NULL,
  `zone_name` varchar(50) NOT NULL,
  `capacity` int(10) unsigned NOT NULL,
  `admin_id` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`zone_id`),
  KEY `fk_area_admin` (`admin_id`),
  CONSTRAINT `fk_area_admin` FOREIGN KEY (`admin_id`) REFERENCES `admin` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `parking_area`
--

LOCK TABLES `parking_area` WRITE;
/*!40000 ALTER TABLE `parking_area` DISABLE KEYS */;
INSERT INTO `parking_area` VALUES ('A','North Wing',4,1),('B','South Wing',3,2);
/*!40000 ALTER TABLE `parking_area` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `parking_slot`
--

DROP TABLE IF EXISTS `parking_slot`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `parking_slot` (
  `zone_id` varchar(10) NOT NULL,
  `slot_id` varchar(10) NOT NULL,
  `floor_level` tinyint(4) NOT NULL DEFAULT 0,
  `occupancy` enum('Free','Occupied') NOT NULL DEFAULT 'Free',
  `slot_type` enum('Standard','Emergency','VIP') NOT NULL DEFAULT 'Standard',
  `entry_time` datetime DEFAULT NULL,
  `exit_time` datetime DEFAULT NULL,
  `cat_id` int(10) unsigned NOT NULL,
  `license_plate` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`zone_id`,`slot_id`),
  UNIQUE KEY `uq_slot_vehicle` (`license_plate`),
  KEY `fk_slot_category` (`cat_id`),
  CONSTRAINT `fk_slot_area` FOREIGN KEY (`zone_id`) REFERENCES `parking_area` (`zone_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_slot_category` FOREIGN KEY (`cat_id`) REFERENCES `vehicle_category` (`cat_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_slot_vehicle` FOREIGN KEY (`license_plate`) REFERENCES `vehicles` (`license_plate`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `chk_slot_times` CHECK (`exit_time` is null or `entry_time` is null or `exit_time` >= `entry_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `parking_slot`
--

LOCK TABLES `parking_slot` WRITE;
/*!40000 ALTER TABLE `parking_slot` DISABLE KEYS */;
INSERT INTO `parking_slot` VALUES ('A','A-01',0,'Occupied','Standard','2026-12-06 08:15:00',NULL,1,'DHA-GA-11-1111'),('A','A-02',0,'Occupied','VIP','2026-12-06 09:00:00',NULL,1,'DHA-HA-22-2222'),('A','A-03',0,'Free','Emergency','2026-12-05 14:00:00','2026-12-05 15:30:00',3,NULL),('A','A-04',1,'Free','Standard',NULL,NULL,1,NULL),('B','B-01',1,'Occupied','Standard','2026-12-06 10:20:00',NULL,2,'DHA-LA-33-3333'),('B','B-02',1,'Free','Standard','2026-12-05 09:00:00','2026-12-05 13:45:00',1,NULL),('B','B-03',1,'Free','Standard',NULL,NULL,2,NULL);
/*!40000 ALTER TABLE `parking_slot` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_slot_block_ins
BEFORE INSERT ON parking_slot
FOR EACH ROW
BEGIN
    IF NEW.license_plate IS NOT NULL AND
       (SELECT access_status FROM vehicles WHERE license_plate = NEW.license_plate) = 'Blocked' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Entry denied: this vehicle is blacklisted (Access Status = Blocked).';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_slot_block_upd
BEFORE UPDATE ON parking_slot
FOR EACH ROW
BEGIN
    IF NEW.license_plate IS NOT NULL
       AND NOT (NEW.license_plate <=> OLD.license_plate)
       AND (SELECT access_status FROM vehicles WHERE license_plate = NEW.license_plate) = 'Blocked' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Entry denied: this vehicle is blacklisted (Access Status = Blocked).';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `payment`
--

DROP TABLE IF EXISTS `payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `payment` (
  `slip_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `base_rate` decimal(10,2) NOT NULL,
  `demand_multiply` decimal(4,2) NOT NULL DEFAULT 1.00,
  `v_type_multiply` decimal(4,2) NOT NULL DEFAULT 1.00,
  `peak_hour_charge` decimal(10,2) NOT NULL DEFAULT 0.00,
  `loyalty_discount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `vat` decimal(10,2) NOT NULL DEFAULT 0.00,
  `zone_id` varchar(10) NOT NULL,
  `slot_id` varchar(10) NOT NULL,
  PRIMARY KEY (`slip_id`),
  KEY `fk_payment_slot` (`zone_id`,`slot_id`),
  CONSTRAINT `fk_payment_slot` FOREIGN KEY (`zone_id`, `slot_id`) REFERENCES `parking_slot` (`zone_id`, `slot_id`) ON UPDATE CASCADE,
  CONSTRAINT `chk_payment_amounts` CHECK (`base_rate` >= 0 and `demand_multiply` > 0 and `v_type_multiply` > 0 and `peak_hour_charge` >= 0 and `loyalty_discount` >= 0 and `vat` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment`
--

LOCK TABLES `payment` WRITE;
/*!40000 ALTER TABLE `payment` DISABLE KEYS */;
INSERT INTO `payment` VALUES (1,60.00,1.20,1.50,20.00,0.00,15.00,'A','A-03'),(2,80.00,1.00,1.00,0.00,10.00,12.00,'B','B-02'),(3,50.00,1.10,1.00,10.00,5.00,8.00,'B','B-02');
/*!40000 ALTER TABLE `payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `review`
--

DROP TABLE IF EXISTS `review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `review` (
  `review_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `text` text DEFAULT NULL,
  `submit_date` date NOT NULL DEFAULT curdate(),
  `rating_score` tinyint(3) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`review_id`),
  KEY `fk_review_customer` (`user_id`),
  CONSTRAINT `fk_review_customer` FOREIGN KEY (`user_id`) REFERENCES `customer` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_rating` CHECK (`rating_score` between 1 and 5)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `review`
--

LOCK TABLES `review` WRITE;
/*!40000 ALTER TABLE `review` DISABLE KEYS */;
INSERT INTO `review` VALUES (1,'Easy to find a slot and the slip was clear.','2026-12-05',5,3),(2,'Exit gate was slow during peak hour.','2026-12-05',3,4),(3,'Good service for my emergency vehicle.','2026-12-06',4,5);
/*!40000 ALTER TABLE `review` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `suggest`
--

DROP TABLE IF EXISTS `suggest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `suggest` (
  `slip_id` int(10) unsigned NOT NULL,
  `suggestions` varchar(255) NOT NULL,
  PRIMARY KEY (`slip_id`,`suggestions`),
  CONSTRAINT `fk_suggest_payment` FOREIGN KEY (`slip_id`) REFERENCES `payment` (`slip_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `suggest`
--

LOCK TABLES `suggest` WRITE;
/*!40000 ALTER TABLE `suggest` DISABLE KEYS */;
INSERT INTO `suggest` VALUES (1,'Park before 9 AM to avoid the peak hour charge'),(2,'You are 2 visits away from a loyalty discount'),(3,'Monthly pass is cheaper for daily parking');
/*!40000 ALTER TABLE `suggest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_act_log`
--

DROP TABLE IF EXISTS `sys_act_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sys_act_log` (
  `log_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `actions` varchar(255) NOT NULL,
  `anomaly_flag` tinyint(1) NOT NULL DEFAULT 0,
  `user_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`log_id`),
  KEY `fk_log_user` (`user_id`),
  CONSTRAINT `fk_log_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_act_log`
--

LOCK TABLES `sys_act_log` WRITE;
/*!40000 ALTER TABLE `sys_act_log` DISABLE KEYS */;
INSERT INTO `sys_act_log` VALUES (1,'Admin login',0,1),(2,'Changed base rate of zone A from 50 to 60',0,1),(3,'Customer login',0,3),(4,'Vehicle DHA-GA-11-1111 assigned to slot A-01',0,3),(5,'3 failed login attempts',1,6),(6,'Entry attempt by blacklisted vehicle DHA-KA-55-5555',1,6);
/*!40000 ALTER TABLE `sys_act_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user` (
  `user_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `password` varchar(255) NOT NULL,
  `user_type` enum('Admin','Customer') NOT NULL,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user`
--

LOCK TABLES `user` WRITE;
/*!40000 ALTER TABLE `user` DISABLE KEYS */;
INSERT INTO `user` VALUES (1,'240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','Admin'),(2,'becf77f3ec82a43422b7712134d1860e3205c6ce778b08417a7389b43f2b4661','Admin'),(3,'c8e7f8973f75301f03fe793f3d95ec27c71bb8a57574db9a6034b0025e546a3a','Customer'),(4,'2df4f01039af8c1346aebc6c2834636b03791ed0c3ceffbc6d4a9479f748c1f0','Customer'),(5,'efaafd2c613374435551ab84f380c7e426d4beed2584c87fc9825fa86d2ac44c','Customer'),(6,'4ea56c37f0e6fafb0ad6cdf169e19c14de2fb09bb82ad11ecf2d1967b3978535','Customer');
/*!40000 ALTER TABLE `user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary table structure for view `v_payment_final_fee`
--

DROP TABLE IF EXISTS `v_payment_final_fee`;
/*!50001 DROP VIEW IF EXISTS `v_payment_final_fee`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_payment_final_fee` AS SELECT
 1 AS `slip_id`,
  1 AS `zone_id`,
  1 AS `slot_id`,
  1 AS `final_fee` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_slot_duration`
--

DROP TABLE IF EXISTS `v_slot_duration`;
/*!50001 DROP VIEW IF EXISTS `v_slot_duration`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_slot_duration` AS SELECT
 1 AS `zone_id`,
  1 AS `slot_id`,
  1 AS `license_plate`,
  1 AS `entry_time`,
  1 AS `exit_time`,
  1 AS `duration_minutes` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_user_activity`
--

DROP TABLE IF EXISTS `v_user_activity`;
/*!50001 DROP VIEW IF EXISTS `v_user_activity`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_user_activity` AS SELECT
 1 AS `user_id`,
  1 AS `user_type`,
  1 AS `activity_frequency` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_vehicle_scores`
--

DROP TABLE IF EXISTS `v_vehicle_scores`;
/*!50001 DROP VIEW IF EXISTS `v_vehicle_scores`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_vehicle_scores` AS SELECT
 1 AS `license_plate`,
  1 AS `access_status`,
  1 AS `violation_count`,
  1 AS `penalty_score`,
  1 AS `risk_score` */;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `vehicle_category`
--

DROP TABLE IF EXISTS `vehicle_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vehicle_category` (
  `cat_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `cat_type` varchar(50) NOT NULL,
  PRIMARY KEY (`cat_id`),
  UNIQUE KEY `uq_cat_type` (`cat_type`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_category`
--

LOCK TABLES `vehicle_category` WRITE;
/*!40000 ALTER TABLE `vehicle_category` DISABLE KEYS */;
INSERT INTO `vehicle_category` VALUES (1,'Car'),(3,'Microbus'),(2,'Motorbike');
/*!40000 ALTER TABLE `vehicle_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicles`
--

DROP TABLE IF EXISTS `vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vehicles` (
  `license_plate` varchar(20) NOT NULL,
  `reg_status` enum('Registered','Unregistered') NOT NULL DEFAULT 'Registered',
  `access_status` enum('Allowed','Blocked') NOT NULL DEFAULT 'Allowed',
  `vehicle_type` enum('Standard','Emergency','VIP') NOT NULL DEFAULT 'Standard',
  `user_id` int(10) unsigned NOT NULL,
  `cat_id` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`license_plate`),
  KEY `fk_vehicles_customer` (`user_id`),
  KEY `fk_vehicles_category` (`cat_id`),
  CONSTRAINT `fk_vehicles_category` FOREIGN KEY (`cat_id`) REFERENCES `vehicle_category` (`cat_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_vehicles_customer` FOREIGN KEY (`user_id`) REFERENCES `customer` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicles`
--

LOCK TABLES `vehicles` WRITE;
/*!40000 ALTER TABLE `vehicles` DISABLE KEYS */;
INSERT INTO `vehicles` VALUES ('DHA-CHA-44-4444','Registered','Allowed','Emergency',5,3),('DHA-GA-11-1111','Registered','Allowed','Standard',3,1),('DHA-HA-22-2222','Registered','Allowed','VIP',3,1),('DHA-KA-55-5555','Unregistered','Blocked','Standard',6,1),('DHA-LA-33-3333','Registered','Allowed','Standard',4,2);
/*!40000 ALTER TABLE `vehicles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `violations`
--

DROP TABLE IF EXISTS `violations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `violations` (
  `violation_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `violation_type` varchar(50) NOT NULL,
  `license_plate` varchar(20) NOT NULL,
  PRIMARY KEY (`violation_id`),
  KEY `fk_violation_vehicle` (`license_plate`),
  CONSTRAINT `fk_violation_vehicle` FOREIGN KEY (`license_plate`) REFERENCES `vehicles` (`license_plate`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `violations`
--

LOCK TABLES `violations` WRITE;
/*!40000 ALTER TABLE `violations` DISABLE KEYS */;
INSERT INTO `violations` VALUES (1,'Overstay','DHA-LA-33-3333'),(2,'Overstay','DHA-KA-55-5555'),(3,'Wrong slot','DHA-KA-55-5555'),(4,'Overstay','DHA-KA-55-5555');
/*!40000 ALTER TABLE `violations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'parknova'
--

--
-- Current Database: `parknova`
--

USE `parknova`;

--
-- Final view structure for view `v_payment_final_fee`
--

/*!50001 DROP VIEW IF EXISTS `v_payment_final_fee`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_payment_final_fee` AS select `p`.`slip_id` AS `slip_id`,`p`.`zone_id` AS `zone_id`,`p`.`slot_id` AS `slot_id`,round(`p`.`base_rate` * `p`.`demand_multiply` * `p`.`v_type_multiply` + `p`.`peak_hour_charge` - `p`.`loyalty_discount` + coalesce((select sum(`a`.`extra_fee`) from `additional_fee` `a` where `a`.`slip_id` = `p`.`slip_id`),0) + `p`.`vat`,2) AS `final_fee` from `payment` `p` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_slot_duration`
--

/*!50001 DROP VIEW IF EXISTS `v_slot_duration`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_slot_duration` AS select `parking_slot`.`zone_id` AS `zone_id`,`parking_slot`.`slot_id` AS `slot_id`,`parking_slot`.`license_plate` AS `license_plate`,`parking_slot`.`entry_time` AS `entry_time`,`parking_slot`.`exit_time` AS `exit_time`,timestampdiff(MINUTE,`parking_slot`.`entry_time`,coalesce(`parking_slot`.`exit_time`,current_timestamp())) AS `duration_minutes` from `parking_slot` where `parking_slot`.`entry_time` is not null */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_user_activity`
--

/*!50001 DROP VIEW IF EXISTS `v_user_activity`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_user_activity` AS select `u`.`user_id` AS `user_id`,`u`.`user_type` AS `user_type`,count(`l`.`log_id`) AS `activity_frequency` from (`user` `u` left join `sys_act_log` `l` on(`l`.`user_id` = `u`.`user_id`)) group by `u`.`user_id`,`u`.`user_type` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_vehicle_scores`
--

/*!50001 DROP VIEW IF EXISTS `v_vehicle_scores`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_vehicle_scores` AS select `v`.`license_plate` AS `license_plate`,`v`.`access_status` AS `access_status`,count(`vi`.`violation_id`) AS `violation_count`,count(`vi`.`violation_id`) * 10 AS `penalty_score`,case when count(`vi`.`violation_id`) >= 3 then 'High' when count(`vi`.`violation_id`) >= 1 then 'Medium' else 'Low' end AS `risk_score` from (`vehicles` `v` left join `violations` `vi` on(`vi`.`license_plate` = `v`.`license_plate`)) group by `v`.`license_plate`,`v`.`access_status` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-06 11:50:53
