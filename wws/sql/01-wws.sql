-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Server-Version:               11.8.6-MariaDB - MariaDB Server
-- Server-Betriebssystem:        Win64
-- HeidiSQL Version:             12.17.0.7270
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

-- Exportiere Struktur von Tabelle wws.artikel
CREATE TABLE IF NOT EXISTS `artikel` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `artikelnr` varchar(100) NOT NULL,
  `bezeichnung` varchar(100) NOT NULL,
  `preis` decimal(10,2) DEFAULT NULL,
  `warengruppe_id` int(11) DEFAULT NULL,
  `lieferant_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `artikelnr` (`artikelnr`) USING BTREE,
  KEY `warengruppe_id` (`warengruppe_id`) USING BTREE,
  KEY `lieferant_id` (`lieferant_id`) USING BTREE,
  CONSTRAINT `artikel_ibfk_1` FOREIGN KEY (`warengruppe_id`) REFERENCES `warengruppen` (`id`),
  CONSTRAINT `artikel_ibfk_2` FOREIGN KEY (`lieferant_id`) REFERENCES `lieferanten` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=104 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_german2_ci;

-- Exportiere Daten aus Tabelle wws.artikel: ~100 rows (ungefähr)
DELETE FROM `artikel`;
INSERT INTO `artikel` (`id`, `artikelnr`, `bezeichnung`, `preis`, `warengruppe_id`, `lieferant_id`) VALUES
	(1, 'EL-4872-X', 'Bluetooth Kopfhörer Over-Ear', 89.99, 1, 3),
	(3, 'EL-7734-M', 'Smartwatch Fitness Tracker', 20.00, 1, NULL),
	(4, 'EL-2256-P', 'WLAN Router Dual-Band', 69.99, 1, 5),
	(5, 'EL-9901-A', 'Powerbank 20000mAh', 39.99, 1, 3),
	(6, 'EL-3347-T', 'LED Schreibtischlampe dimmbar', 34.99, 1, 8),
	(7, 'EL-5512-R', 'Mechanische Gaming Tastatur', 119.99, 1, 2),
	(8, 'EL-6623-V', 'Webcam Full HD 1080p', 59.99, 1, 6),
	(9, 'EL-8841-W', 'Externe SSD 1TB', 99.99, 1, 4),
	(10, 'EL-1027-Z', 'Kabelloser Lautsprecher wasserdicht', 79.99, NULL, 9),
	(11, 'EL-3398-N', 'Digitaler Bilderrahmen 10 Zoll', 44.99, NULL, 1),
	(12, 'EL-4451-K', 'Steckdosenleiste mit USB 6-fach', 24.99, 1, 7),
	(13, 'EL-7720-J', 'Noise Cancelling Ohrstöpsel', 129.99, 1, 5),
	(14, 'EL-9934-B', 'Smart Home Steckdose WLAN', 19.99, 1, 10),
	(15, 'EL-2281-C', 'Raspberry Pi 5 Starter Set', 89.99, 1, 3),
	(16, 'EL-5563-D', 'Gaming Maus 16000 DPI', 54.99, 1, 6),
	(17, 'EL-8819-E', 'Monitor 27 Zoll Full HD', 229.99, 1, 2),
	(18, 'EL-1145-F', 'Druckerpatrone Set 4 Farben', 29.99, 1, 8),
	(19, 'EL-3372-G', 'Kabellose Ladestation 15W', 27.99, 1, 4),
	(20, 'EL-6648-H', 'Tablet Hülle mit Tastatur 10 Zoll', 42.99, 1, 9),
	(21, 'HH-2233-A', 'Edelstahl Kochtopf Set 5-teilig', 79.99, 2, 1),
	(22, 'HH-4456-B', 'Kaffeevollautomat mit Milchschäumer', 449.99, 2, 6),
	(23, 'HH-7789-C', 'Handmixer 350 Watt', 34.99, NULL, 3),
	(24, 'HH-1122-D', 'Bügeleisen mit Dampfstoß', 49.99, 2, 7),
	(25, 'HH-3345-E', 'Wasserkocher 1.7L Edelstahl', 29.99, 2, 5),
	(26, 'HH-6678-F', 'Toaster 4-Scheiben', 39.99, 2, 2),
	(27, 'HH-9911-G', 'Staubsauger Beutellos 2400W', 119.99, 2, 8),
	(28, 'HH-5534-H', 'Schneidebrett Bambus XXL', 22.99, 2, 4),
	(29, 'HH-8867-I', 'Messerset 6-teilig rostfrei', 59.99, 2, 10),
	(30, 'HH-2290-J', 'Luftreiniger HEPA Filter', 139.99, 2, 1),
	(31, 'HH-4413-K', 'Mikrowelle 800 Watt 20L', 89.99, 2, 6),
	(32, 'HH-7746-L', 'Salatschleuder mit Seilzug', 19.99, 2, 3),
	(33, 'HH-1179-M', 'Pfannen Set Antihaft 3-teilig', 64.99, 2, 9),
	(34, 'HH-3302-N', 'Thermoskanne 1L doppelwandig', 27.99, 2, 5),
	(35, 'HH-6635-O', 'Küchenwaage digital 5kg', 15.99, 2, 7),
	(36, 'HH-9968-P', 'Tiefkühlschublade 60L', 199.99, 2, 2),
	(37, 'HH-5501-Q', 'Saugroboter mit App-Steuerung', 279.99, 2, 8),
	(38, 'HH-8834-R', 'Wäscheständer Alu klappbar', 34.99, 2, 4),
	(39, 'HH-2267-S', 'Raumduft Diffuser mit Timer', 24.99, 2, 10),
	(40, 'HH-4400-T', 'Mixer Standmixer 1200W Glas', 69.99, 2, 1),
	(41, 'BU-3311-A', 'Aktenvernichter Mikroschnitt P-4', 79.99, 3, 5),
	(42, 'BU-5544-B', 'Tintenstrahldrucker A4 WLAN', 24.99, 3, 2),
	(43, 'BU-7767-C', 'Schreibtischorganizer Bambus', 18.99, 3, 9),
	(44, 'BU-1100-D', 'Druckerpapier A4 80g 500 Blatt', 6.99, 3, 4),
	(45, 'BU-4433-E', 'Heftgerät elektrisch 25 Blatt', 39.99, 3, 7),
	(46, 'BU-6666-F', 'Locher 2-fach 40 Blatt silber', 12.99, 3, 3),
	(47, 'BU-9999-G', 'Ordner A4 8cm breit blau 10er Pack', 21.99, 3, 6),
	(48, 'BU-2232-H', 'Kugelschreiber Set 20-teilig blau', 8.99, NULL, 1),
	(49, 'BU-5565-I', 'Whiteboard magnetisch 120x90cm', 89.99, 3, 10),
	(50, 'BU-8898-J', 'Taschenrechner wissenschaftlich', 19.99, 3, 8),
	(51, 'BU-1131-K', 'Flipchart mit Papierblock 65x98cm', 109.99, 3, 5),
	(52, 'BU-3364-L', 'Textmarker Set 8 Farben', 7.99, 3, 2),
	(53, 'BU-6697-M', 'Klebefilm Rollen 10er Set 19mm', 9.99, 3, 9),
	(54, 'BU-9920-N', 'Briefumschläge C4 haftklebend 250 Stk.', 17.99, 3, 4),
	(55, 'BU-2253-O', 'Präsentationsmappe A4 transparent 10er', 13.99, 3, 7),
	(56, 'BU-5586-P', 'Ergonomischer Bürostuhl mit Armlehnen', 249.99, 3, 3),
	(57, 'BU-8819-Q', 'Schreibtisch elektrisch höhenverstellbar', 549.99, 3, 6),
	(58, 'BU-1152-R', 'Monitorständer mit USB-Hub', 44.99, 3, 1),
	(59, 'BU-4485-S', 'Visitenkartenhalter Edelstahl', 11.99, 3, 10),
	(60, 'BU-7718-T', 'Notizbuch A5 liniert Hardcover', 9.99, 3, 8),
	(61, 'SP-4421-A', 'Yoga Matte rutschfest 6mm', 29.99, 4, 4),
	(62, 'SP-7754-B', 'Hantelset verstellbar 2x10kg', 79.99, 4, 9),
	(63, 'SP-1187-C', 'Fahrradhelm Gr. M CE-zertifiziert', 59.99, 4, 2),
	(64, 'SP-3310-D', 'Laufschuhe Herren Gr. 42', 89.99, 4, NULL),
	(65, 'SP-6643-E', 'Tennisschläger für Einsteiger', 44.99, 4, 5),
	(66, 'SP-9976-F', 'Fitnesselastikband Set 5 Stärken', 22.99, 4, 3),
	(67, 'SP-2209-G', 'Trinkflasche Edelstahl 750ml', 19.99, 4, 1),
	(68, 'SP-5542-H', 'Badmintonset 4 Schläger und Netz', 39.99, 4, 10),
	(69, 'SP-8875-I', 'Schlafsack 3-Jahreszeiten bis -5°C', 69.99, 4, 6),
	(70, 'SP-1108-J', 'Campingkocher Gas 3000W', 34.99, 4, 8),
	(71, 'SP-4441-K', 'Kletterseil 10mm 60m', 89.99, 4, 4),
	(72, 'SP-7774-L', 'SUP Board aufblasbar 320cm', 349.99, 4, 9),
	(73, 'SP-1107-M', 'Fahrradpumpe mit Manometer', 24.99, 4, 2),
	(74, 'SP-3340-N', 'Fußball Gr. 5 FIFA approved', 49.99, 4, 7),
	(75, 'SP-6673-O', 'Skibrille UV400 verspiegelt', 39.99, NULL, 5),
	(76, 'SP-9906-P', 'Pezziball 65cm mit Pumpe', 18.99, 4, 3),
	(77, 'SP-2239-Q', 'Springseil mit Zähler digital', 14.99, 4, 1),
	(78, 'SP-5572-R', 'GPS Fahrradcomputer kabellos', 79.99, 4, 10),
	(79, 'SP-8805-S', 'Kniebandage Gr. M Links & Rechts', 27.99, 4, 6),
	(80, 'SP-1138-T', 'Tischtennis Set 2 Schläger + 6 Bälle', 29.99, 4, 8),
	(81, 'LM-2244-A', 'Olivenöl Extra Vergine 1L', 12.99, 5, 5),
	(82, 'LM-4477-B', 'Röstkaffee Bohnen 1kg Arabica', 18.99, 5, 1),
	(83, 'LM-6600-C', 'Pasta Spaghetti 500g Durum', 2.49, 5, NULL),
	(84, 'LM-8833-D', 'Tomatensoße Bio 400g Glas', 3.99, 5, 4),
	(85, 'LM-1166-E', 'Mandelmilch ungesüßt 1L', 2.99, 5, 7),
	(86, 'LM-3399-F', 'Honig Wildblüte 500g Glas', 8.99, 5, 3),
	(87, 'LM-5522-G', 'Müsli Knusper Schoko 750g', 5.49, 5, 6),
	(88, 'LM-7755-H', 'Mineralwasser still 6x1,5L', 4.99, 5, 2),
	(89, 'LM-9988-I', 'Meersalz grob 1kg Mühle', 4.49, 5, 10),
	(90, 'LM-2211-J', 'Vollkornbrot Mehrkorn 500g', 3.49, 5, 8),
	(91, 'LM-4544-K', 'Griechischer Joghurt 10% 500g', 2.79, 5, 5),
	(92, 'LM-7877-L', 'Quinoa Bio 500g', 6.99, 5, 1),
	(93, 'LM-1110-M', 'Erdnussbutter cremig 350g', 4.29, 5, 9),
	(94, 'LM-3343-N', 'Dunkle Schokolade 85% 100g', 2.99, 5, 4),
	(95, 'LM-5576-O', 'Haferflocken zart 1kg', 2.19, 5, 7),
	(96, 'LM-7709-P', 'Balsamico Essig 8 Jahre gereift 250ml', 9.99, 5, 3),
	(97, 'LM-9942-Q', 'Kokosöl Bio nativ 500ml', 10.99, 5, 6),
	(98, 'LM-2275-R', 'Linsen rot 500g', 3.29, NULL, 2),
	(99, 'LM-4408-S', 'Ahornsirup Grad A dunkel 250ml', 7.49, 5, 10),
	(100, 'LM-6641-T', 'Cashewkerne geröstet gesalzen 200g', 6.99, 5, 8),
	(101, '4711', 'testomat', NULL, NULL, NULL);

-- Exportiere Struktur von Tabelle wws.artikel_audit
CREATE TABLE IF NOT EXISTS `artikel_audit` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `artikel_id` int(11) DEFAULT NULL,
  `spalte_name` varchar(50) DEFAULT NULL,
  `alter_wert` decimal(10,2) DEFAULT NULL,
  `neuer_wert` decimal(10,2) DEFAULT NULL,
  `geändert_am` datetime DEFAULT current_timestamp(),
  `geändert_von` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_german2_ci;

-- Exportiere Daten aus Tabelle wws.artikel_audit: ~6 rows (ungefähr)
DELETE FROM `artikel_audit`;
INSERT INTO `artikel_audit` (`id`, `artikel_id`, `spalte_name`, `alter_wert`, `neuer_wert`, `geändert_am`, `geändert_von`) VALUES
	(1, 1, 'preis', 89.99, 19.99, '2026-03-09 13:57:48', 'kk@localhost'),
	(2, 1, 'preis', 19.99, 89.99, '2026-03-09 14:06:18', 'kk@localhost'),
	(3, 3, 'preis', 149.99, 164.99, '2026-04-14 11:21:51', 'kk@localhost'),
	(4, 3, 'preis', 164.99, 20.00, '2026-04-14 11:22:26', 'kk@localhost'),
	(5, 42, 'preis', 129.99, 24.99, '2026-04-22 09:54:17', 'kk@localhost'),
	(6, 42, 'preis', 129.99, 24.99, '2026-04-22 09:54:17', 'anna.schmidt');

-- Exportiere Struktur von Tabelle wws.belege
CREATE TABLE IF NOT EXISTS `belege` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `belegnr` int(11) NOT NULL,
  `belegart` enum('Angebot','Auftrag','Rechnung') NOT NULL,
  `belegdatum` date NOT NULL,
  `kunden_id` int(11) NOT NULL,
  `mitarbeiter_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `belegnr` (`belegnr`),
  KEY `kunden_id` (`kunden_id`),
  KEY `mitarbeiter_id` (`mitarbeiter_id`),
  CONSTRAINT `belege_ibfk_1` FOREIGN KEY (`kunden_id`) REFERENCES `kunden` (`id`),
  CONSTRAINT `belege_ibfk_2` FOREIGN KEY (`mitarbeiter_id`) REFERENCES `mitarbeiter` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_german2_ci;

-- Exportiere Daten aus Tabelle wws.belege: ~50 rows (ungefähr)
DELETE FROM `belege`;
INSERT INTO `belege` (`id`, `belegnr`, `belegart`, `belegdatum`, `kunden_id`, `mitarbeiter_id`) VALUES
	(1, 100001, 'Angebot', '2024-02-01', 12, 3),
	(2, 100002, 'Auftrag', '2024-02-03', 7, 1),
	(3, 100003, 'Rechnung', '2024-02-04', 22, 4),
	(4, 100004, 'Angebot', '2024-02-05', 3, 5),
	(5, 100005, 'Rechnung', '2024-02-06', 15, 2),
	(6, 100006, 'Auftrag', '2024-02-08', 27, 1),
	(7, 100007, 'Angebot', '2024-02-09', 10, 3),
	(8, 100008, 'Rechnung', '2024-02-10', 5, NULL),
	(9, 100009, 'Auftrag', '2024-02-11', 18, 2),
	(10, 100010, 'Auftrag', '2024-02-12', 14, 3),
	(11, 100011, 'Rechnung', '2024-02-13', 6, 1),
	(12, 100012, 'Angebot', '2024-02-14', 19, 5),
	(13, 100013, 'Rechnung', '2024-02-15', 11, 4),
	(14, 100014, 'Auftrag', '2024-02-16', 23, 2),
	(15, 100015, 'Rechnung', '2024-02-18', 8, NULL),
	(16, 100016, 'Angebot', '2024-02-19', 2, NULL),
	(17, 100017, 'Auftrag', '2024-02-20', 25, 5),
	(18, 100018, 'Angebot', '2024-02-21', 30, 4),
	(19, 100019, 'Rechnung', '2024-02-22', 4, 2),
	(20, 100020, 'Auftrag', '2024-02-23', 16, 1),
	(21, 100021, 'Angebot', '2024-02-24', 16, 2),
	(22, 100022, 'Rechnung', '2024-02-25', 20, 3),
	(23, 100023, 'Auftrag', '2024-02-26', 13, 4),
	(24, 100024, 'Rechnung', '2024-02-27', 21, 5),
	(25, 100025, 'Angebot', '2024-02-28', 20, 3),
	(26, 100026, 'Rechnung', '2024-03-01', 1, 1),
	(27, 100027, 'Auftrag', '2024-03-02', 9, 2),
	(28, 100028, 'Angebot', '2024-03-03', 24, 4),
	(29, 100029, 'Rechnung', '2024-03-04', 28, 5),
	(30, 100030, 'Angebot', '2024-03-05', 26, 3),
	(31, 100031, 'Auftrag', '2024-03-06', 12, 4),
	(32, 100032, 'Rechnung', '2024-03-07', 7, 2),
	(33, 100033, 'Angebot', '2024-03-08', 3, 1),
	(34, 100034, 'Auftrag', '2024-03-09', 15, 5),
	(35, 100035, 'Rechnung', '2024-03-10', 11, 3),
	(36, 100036, 'Auftrag', '2024-03-11', 22, 4),
	(37, 100037, 'Angebot', '2024-03-12', 10, 2),
	(38, 100038, 'Rechnung', '2024-03-13', 6, 3),
	(39, 100039, 'Auftrag', '2024-03-14', 18, 1),
	(40, 100040, 'Angebot', '2024-03-15', 5, NULL),
	(41, 100041, 'Rechnung', '2024-03-16', 14, 3),
	(42, 100042, 'Auftrag', '2024-03-17', 23, 5),
	(43, 100043, 'Angebot', '2024-03-18', 8, NULL),
	(44, 100044, 'Rechnung', '2024-03-19', 21, 2),
	(45, 100045, 'Auftrag', '2024-03-20', 19, 1),
	(46, 100046, 'Angebot', '2024-03-21', 20, 5),
	(47, 100047, 'Auftrag', '2024-03-22', 25, 2),
	(48, 100048, 'Rechnung', '2024-03-23', 30, 3),
	(49, 100049, 'Angebot', '2024-03-24', 16, 4),
	(50, 100050, 'Rechnung', '2024-03-25', 13, 1);

-- Exportiere Struktur von Tabelle wws.belegpositionen
CREATE TABLE IF NOT EXISTS `belegpositionen` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `beleg_id` int(11) NOT NULL,
  `artikel_id` int(11) NOT NULL,
  `menge` int(11) DEFAULT NULL,
  `einzelpreis` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `beleg_id` (`beleg_id`),
  KEY `artikel_id` (`artikel_id`),
  CONSTRAINT `belegpositionen_ibfk_1` FOREIGN KEY (`beleg_id`) REFERENCES `belege` (`id`),
  CONSTRAINT `belegpositionen_ibfk_2` FOREIGN KEY (`artikel_id`) REFERENCES `artikel_alt` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=251 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_german2_ci;

-- Exportiere Daten aus Tabelle wws.belegpositionen: ~250 rows (ungefähr)
DELETE FROM `belegpositionen`;
INSERT INTO `belegpositionen` (`id`, `beleg_id`, `artikel_id`, `menge`, `einzelpreis`) VALUES
	(1, 1, 1, 3, 19.90),
	(2, 1, 2, 5, 12.50),
	(3, 1, 3, 2, 45.00),
	(4, 1, 4, 7, 33.20),
	(5, 1, 5, 1, 55.00),
	(6, 2, 6, 4, 22.90),
	(7, 2, 7, 1, 18.80),
	(8, 2, 8, 3, 29.00),
	(9, 2, 9, 9, 31.40),
	(10, 2, 10, 2, 66.00),
	(11, 3, 11, 6, 44.00),
	(12, 3, 12, 2, 17.90),
	(13, 3, 13, 5, 27.50),
	(14, 3, 14, 4, 61.00),
	(15, 3, 15, 7, 39.99),
	(16, 4, 16, 1, 55.90),
	(17, 4, 17, 3, 22.20),
	(18, 4, 18, 4, 60.00),
	(19, 4, 19, 2, 13.50),
	(20, 4, 20, 8, 74.00),
	(21, 5, 21, 3, 88.00),
	(22, 5, 22, 2, 15.90),
	(23, 5, 23, 6, 44.40),
	(24, 5, 24, 1, 19.50),
	(25, 5, 25, 7, 52.00),
	(26, 6, 26, 5, 33.90),
	(27, 6, 27, 2, 14.80),
	(28, 6, 28, 3, 22.00),
	(29, 6, 29, 9, 77.00),
	(30, 6, 30, 4, 26.40),
	(31, 7, 31, 3, 15.20),
	(32, 7, 32, 6, 66.60),
	(33, 7, 33, 1, 11.00),
	(34, 7, 34, 2, 45.90),
	(35, 7, 35, 8, 54.00),
	(36, 8, 36, 3, 16.50),
	(37, 8, 37, 7, 79.00),
	(38, 8, 38, 4, 23.80),
	(39, 8, 39, 6, 29.90),
	(40, 8, 40, 1, 12.20),
	(41, 9, 41, 5, 33.30),
	(42, 9, 42, 2, 18.10),
	(43, 9, 43, 9, 83.00),
	(44, 9, 44, 3, 14.20),
	(45, 9, 45, 7, 44.50),
	(46, 10, 46, 2, 55.40),
	(47, 10, 47, 3, 30.80),
	(48, 10, 48, 6, 66.00),
	(49, 10, 49, 1, 19.70),
	(50, 10, 50, 4, 49.99),
	(51, 11, 51, 2, 23.60),
	(52, 11, 52, 8, 88.00),
	(53, 11, 53, 5, 33.50),
	(54, 11, 54, 7, 71.00),
	(55, 11, 55, 1, 12.30),
	(56, 12, 56, 3, 44.50),
	(57, 12, 57, 6, 15.40),
	(58, 12, 58, 2, 99.00),
	(59, 12, 59, 9, 27.80),
	(60, 12, 60, 4, 48.50),
	(61, 13, 61, 7, 38.80),
	(62, 13, 62, 3, 22.10),
	(63, 13, 63, 6, 65.00),
	(64, 13, 64, 1, 18.60),
	(65, 13, 65, 5, 54.40),
	(66, 14, 66, 3, 42.20),
	(67, 14, 67, 9, 91.00),
	(68, 14, 68, 4, 33.90),
	(69, 14, 69, 5, 25.20),
	(70, 14, 70, 2, 19.99),
	(71, 15, 71, 7, 45.20),
	(72, 15, 72, 6, 14.90),
	(73, 15, 73, 5, 77.00),
	(74, 15, 74, 3, 33.30),
	(75, 15, 75, 1, 55.99),
	(76, 16, 76, 2, 66.00),
	(77, 16, 77, 9, 11.50),
	(78, 16, 78, 4, 44.40),
	(79, 16, 79, 3, 23.90),
	(80, 16, 80, 6, 61.00),
	(81, 17, 81, 1, 17.80),
	(82, 17, 82, 3, 53.50),
	(83, 17, 83, 7, 89.00),
	(84, 17, 84, 5, 25.90),
	(85, 17, 85, 2, 18.40),
	(86, 18, 86, 6, 74.00),
	(87, 18, 87, 4, 38.10),
	(88, 18, 88, 3, 12.60),
	(89, 18, 89, 9, 69.00),
	(90, 18, 90, 8, 31.50),
	(91, 19, 91, 5, 22.70),
	(92, 19, 92, 3, 19.90),
	(93, 19, 93, 2, 37.40),
	(94, 19, 94, 7, 81.00),
	(95, 19, 95, 1, 15.20),
	(96, 20, 96, 4, 44.10),
	(97, 20, 97, 6, 27.90),
	(98, 20, 98, 1, 66.00),
	(99, 20, 99, 5, 52.40),
	(100, 20, 100, 8, 39.50),
	(101, 21, 1, 3, 19.90),
	(102, 21, 2, 5, 12.50),
	(103, 21, 3, 2, 45.00),
	(104, 21, 4, 7, 33.20),
	(105, 21, 5, 1, 55.00),
	(106, 22, 6, 4, 22.90),
	(107, 22, 7, 1, 18.80),
	(108, 22, 8, 3, 29.00),
	(109, 22, 9, 9, 31.40),
	(110, 22, 10, 2, 66.00),
	(111, 23, 11, 6, 44.00),
	(112, 23, 12, 2, 17.90),
	(113, 23, 13, 5, 27.50),
	(114, 23, 14, 4, 61.00),
	(115, 23, 15, 7, 39.99),
	(116, 24, 16, 1, 55.90),
	(117, 24, 17, 3, 22.20),
	(118, 24, 18, 4, 60.00),
	(119, 24, 19, 2, 13.50),
	(120, 24, 20, 8, 74.00),
	(121, 25, 21, 3, 88.00),
	(122, 25, 22, 2, 15.90),
	(123, 25, 23, 6, 44.40),
	(124, 25, 24, 1, 19.50),
	(125, 25, 25, 7, 52.00),
	(126, 26, 26, 5, 33.90),
	(127, 26, 27, 2, 14.80),
	(128, 26, 28, 3, 22.00),
	(129, 26, 29, 9, 77.00),
	(130, 26, 30, 4, 26.40),
	(131, 27, 31, 3, 15.20),
	(132, 27, 32, 6, 66.60),
	(133, 27, 33, 1, 11.00),
	(134, 27, 34, 2, 45.90),
	(135, 27, 35, 8, 54.00),
	(136, 28, 36, 3, 16.50),
	(137, 28, 37, 7, 79.00),
	(138, 28, 38, 4, 23.80),
	(139, 28, 39, 6, 29.90),
	(140, 28, 40, 1, 12.20),
	(141, 29, 41, 5, 33.30),
	(142, 29, 42, 2, 18.10),
	(143, 29, 43, 9, 83.00),
	(144, 29, 44, 3, 14.20),
	(145, 29, 45, 7, 44.50),
	(146, 30, 46, 2, 55.40),
	(147, 30, 47, 3, 30.80),
	(148, 30, 48, 6, 66.00),
	(149, 30, 49, 1, 19.70),
	(150, 30, 50, 4, 49.99),
	(151, 31, 51, 2, 23.60),
	(152, 31, 52, 8, 88.00),
	(153, 31, 53, 5, 33.50),
	(154, 31, 54, 7, 71.00),
	(155, 31, 55, 1, 12.30),
	(156, 32, 56, 3, 44.50),
	(157, 32, 57, 6, 15.40),
	(158, 32, 58, 2, 99.00),
	(159, 32, 59, 9, 27.80),
	(160, 32, 60, 4, 48.50),
	(161, 33, 61, 7, 38.80),
	(162, 33, 62, 3, 22.10),
	(163, 33, 63, 6, 65.00),
	(164, 33, 64, 1, 18.60),
	(165, 33, 65, 5, 54.40),
	(166, 34, 66, 3, 42.20),
	(167, 34, 67, 9, 91.00),
	(168, 34, 68, 4, 33.90),
	(169, 34, 69, 5, 25.20),
	(170, 34, 70, 2, 19.99),
	(171, 35, 71, 7, 45.20),
	(172, 35, 72, 6, 14.90),
	(173, 35, 73, 5, 77.00),
	(174, 35, 74, 3, 33.30),
	(175, 35, 75, 1, 55.99),
	(176, 36, 76, 2, 66.00),
	(177, 36, 77, 9, 11.50),
	(178, 36, 78, 4, 44.40),
	(179, 36, 79, 3, 23.90),
	(180, 36, 80, 6, 61.00),
	(181, 37, 81, 1, 17.80),
	(182, 37, 82, 3, 53.50),
	(183, 37, 83, 7, 89.00),
	(184, 37, 84, 5, 25.90),
	(185, 37, 85, 2, 18.40),
	(186, 38, 86, 6, 74.00),
	(187, 38, 87, 4, 38.10),
	(188, 38, 88, 3, 12.60),
	(189, 38, 89, 9, 69.00),
	(190, 38, 90, 8, 31.50),
	(191, 39, 91, 5, 22.70),
	(192, 39, 92, 3, 19.90),
	(193, 39, 93, 2, 37.40),
	(194, 39, 94, 7, 81.00),
	(195, 39, 95, 1, 15.20),
	(196, 40, 96, 4, 44.10),
	(197, 40, 97, 6, 27.90),
	(198, 40, 98, 1, 66.00),
	(199, 40, 99, 5, 52.40),
	(200, 40, 100, 8, 39.50),
	(201, 41, 1, 3, 19.90),
	(202, 41, 2, 5, 12.50),
	(203, 41, 3, 2, 45.00),
	(204, 41, 4, 7, 33.20),
	(205, 41, 5, 1, 55.00),
	(206, 42, 6, 4, 22.90),
	(207, 42, 7, 1, 18.80),
	(208, 42, 8, 3, 29.00),
	(209, 42, 9, 9, 31.40),
	(210, 42, 10, 2, 66.00),
	(211, 43, 11, 6, 44.00),
	(212, 43, 12, 2, 17.90),
	(213, 43, 13, 5, 27.50),
	(214, 43, 14, 4, 61.00),
	(215, 43, 15, 7, 39.99),
	(216, 44, 16, 1, 55.90),
	(217, 44, 17, 3, 22.20),
	(218, 44, 18, 4, 60.00),
	(219, 44, 19, 2, 13.50),
	(220, 44, 20, 8, 74.00),
	(221, 45, 21, 3, 88.00),
	(222, 45, 22, 2, 15.90),
	(223, 45, 23, 6, 44.40),
	(224, 45, 24, 1, 19.50),
	(225, 45, 25, 7, 52.00),
	(226, 46, 26, 5, 33.90),
	(227, 46, 27, 2, 14.80),
	(228, 46, 28, 3, 22.00),
	(229, 46, 29, 9, 77.00),
	(230, 46, 30, 4, 26.40),
	(231, 47, 31, 3, 15.20),
	(232, 47, 32, 6, 66.60),
	(233, 47, 33, 1, 11.00),
	(234, 47, 34, 2, 45.90),
	(235, 47, 35, 8, 54.00),
	(236, 48, 36, 3, 16.50),
	(237, 48, 37, 7, 79.00),
	(238, 48, 38, 4, 23.80),
	(239, 48, 39, 6, 29.90),
	(240, 48, 40, 1, 12.20),
	(241, 49, 41, 5, 33.30),
	(242, 49, 42, 2, 18.10),
	(243, 49, 43, 9, 83.00),
	(244, 49, 44, 3, 14.20),
	(245, 49, 45, 7, 44.50),
	(246, 50, 46, 2, 55.40),
	(247, 50, 47, 3, 30.80),
	(248, 50, 48, 6, 66.00),
	(249, 50, 49, 1, 19.70),
	(250, 50, 50, 4, 49.99);

-- Exportiere Struktur von Prozedur wws.erhoehe_gehalt
DELIMITER //
CREATE PROCEDURE `erhoehe_gehalt`(
	IN `mitarbeiter_id` INT,
	IN `erhoehungsbetrag` DECIMAL(20,6)
)
BEGIN


END//
DELIMITER ;

-- Exportiere Struktur von Tabelle wws.externe_daten
CREATE TABLE IF NOT EXISTS `externe_daten` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `rohdaten` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`rohdaten`)),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci COMMENT='Tabelle zum speichern von JSON Objekten';

-- Exportiere Daten aus Tabelle wws.externe_daten: ~0 rows (ungefähr)
DELETE FROM `externe_daten`;

-- Exportiere Struktur von Tabelle wws.kunden
CREATE TABLE IF NOT EXISTS `kunden` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `kundennr` int(11) NOT NULL,
  `firma` varchar(100) DEFAULT NULL,
  `vorname` varchar(50) DEFAULT NULL,
  `nachname` varchar(50) DEFAULT NULL,
  `strasse` varchar(100) DEFAULT NULL,
  `plz` varchar(10) DEFAULT NULL,
  `ort` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `telefon` varchar(30) DEFAULT NULL,
  `mitarbeiter_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `kundennr` (`kundennr`),
  KEY `FK_kunden_mitarbeiter` (`mitarbeiter_id`),
  CONSTRAINT `FK_kunden_mitarbeiter` FOREIGN KEY (`mitarbeiter_id`) REFERENCES `mitarbeiter` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_german2_ci COMMENT='Wir orientieren uns bei den Nummernkreisen für Kunden und Lieferanten am DATEV-Standard.\r\nDebitoren (Kunden) im Bereich 10.000 bis 69.999\r\nKreditoren (Lieferanten) im Bereich 70.000 bis 99.999';

-- Exportiere Daten aus Tabelle wws.kunden: ~30 rows (ungefähr)
DELETE FROM `kunden`;
INSERT INTO `kunden` (`id`, `kundennr`, `firma`, `vorname`, `nachname`, `strasse`, `plz`, `ort`, `email`, `telefon`, `mitarbeiter_id`) VALUES
	(1, 10001, 'Alpha GmbH', 'Max', 'Muster', 'Hauptstr. 1', '10115', 'Berlin', 'max.muster@alpha.de', '030-1111', 1),
	(2, 10002, 'Beta AG', 'Julia', 'Schmidt', 'Bahnhofstr. 22', '80331', 'München', 'julia.schmidt@beta.de', '089-2222', NULL),
	(3, 10003, 'Gamma KG', 'Peter', 'Weber', 'Ringstr. 5', '50667', 'Köln', 'peter.weber@gamma.de', '0221-3333', 3),
	(4, 10004, 'Delta GmbH', 'Laura', 'Fischer', 'Gartenweg 12', '20095', 'Hamburg', 'laura.fischer@delta.de', '040-4444', 4),
	(5, 10005, 'Epsilon GmbH', 'Thomas', 'Becker', 'Waldweg 8', '70173', 'Stuttgart', 'thomas.becker@epsilon.de', '0711-5555', NULL),
	(6, 10006, 'Zeta AG', 'Nina', 'Koch', 'Wiesenstr. 3', '44135', 'Dortmund', 'nina.koch@zeta.de', '0231-6666', 1),
	(7, 10007, 'Eta GmbH', 'Jonas', 'Richter', 'Birkenweg 10', '90402', 'Nürnberg', 'jonas.richter@eta.de', '0911-7777', 2),
	(8, 10008, 'Theta KG', 'Lisa', 'Schwarz', 'Feldstr. 15', '01067', 'Dresden', 'lisa.schwarz@theta.de', '0351-8888', NULL),
	(9, 10009, 'Iota GmbH', 'Michael', 'Krüger', 'Parkallee 4', '28195', 'Bremen', 'michael.krueger@iota.de', '0421-9999', 4),
	(10, 10010, 'Kappa Ltd.', 'Sophie', 'Hahn', 'Seestr. 9', '33602', 'Bielefeld', 'sophie.hahn@kappa.de', '0521-1010', 5),
	(11, 10011, 'Lambda GmbH', 'Daniel', 'Schuster', 'Hügelweg 14', '97070', 'Würzburg', 'daniel.schuster@lambda.de', '0931-1112', 1),
	(12, 10012, 'Mu AG', 'Hannah', 'Bauer', 'Marktplatz 3', '68159', 'Mannheim', 'hannah.bauer@mu.de', '0621-1314', 2),
	(13, 10013, 'Nu GmbH', 'Leon', 'Wagner', 'Waldstr. 2', '86150', 'Augsburg', 'leon.wagner@nu.de', '0821-1516', 3),
	(14, 10014, 'Xi GmbH', 'Emma', 'Lorenz', 'Fabrikstr. 33', '94032', 'Passau', 'emma.lorenz@xi.de', '0851-1718', 4),
	(15, 10015, 'Omikron KG', 'Felix', 'Maier', 'Hafenweg 11', '48143', 'Münster', 'felix.maier@omikron.de', '0251-1920', 5),
	(16, 10016, 'Pi GmbH', 'Marie', 'Berger', 'Steinweg 20', '52062', 'Aachen', 'marie.berger@pi.de', '0241-2122', 1),
	(17, 10017, 'Rho AG', 'Paul', 'Seidel', 'Kaiserstr. 18', '44137', 'Dortmund', 'paul.seidel@rho.de', '0231-2324', 2),
	(18, 10018, 'Sigma GmbH', 'Clara', 'Frank', 'Neustr. 4', '90403', 'Nürnberg', 'clara.frank@sigma.de', '0911-2526', 3),
	(19, 10019, 'Tau GmbH', 'Lukas', 'Graf', 'Rosenweg 7', '33604', 'Bielefeld', 'lukas.graf@tau.de', '0521-2728', 4),
	(20, 10020, 'Ypsilon AG', 'Sarah', 'Ulrich', 'Dorfstr. 5', '01069', 'Dresden', 'sarah.ulrich@ypsilon.de', '0351-2930', 5),
	(21, 10021, 'Omega GmbH', 'Jan', 'Huber', 'Wiesenweg 9', '70174', 'Stuttgart', 'jan.huber@omega.de', '0711-3132', 1),
	(22, 10022, 'Nova GmbH', 'Mara', 'Schulte', 'Ahornweg 10', '80333', 'München', 'mara.schulte@nova.de', '089-3334', 2),
	(23, 10023, 'Orion AG', 'Tim', 'Schramm', 'Mondstr. 8', '50670', 'Köln', 'tim.schramm@orion.de', '0221-3536', 3),
	(24, 10024, 'Pegasus GmbH', 'Lisa', 'Engel', 'Falkenweg 12', '20097', 'Hamburg', 'lisa.engel@pegasus.de', '040-3738', 4),
	(25, 10025, 'Atlas KG', 'Markus', 'Arnold', 'Hauptweg 7', '10117', 'Berlin', 'markus.arnold@atlas.de', '030-3940', 5),
	(26, 10026, 'Helios GmbH', 'Anna', 'Brandt', 'Lindenstr. 30', '94034', 'Passau', 'anna.brandt@helios.de', '0851-4142', 1),
	(27, 10027, 'Ares GmbH', 'David', 'Metzler', 'Kornweg 1', '97072', 'Würzburg', 'david.metzler@ares.de', '0931-4344', 2),
	(28, 10028, 'Zeus AG', 'Miriam', 'Hartmann', 'Kirchstr. 9', '68161', 'Mannheim', 'miriam.hartmann@zeus.de', '0621-4546', 3),
	(29, 10029, 'Hera GmbH', 'Nick', 'Scholl', 'Alleestr. 19', '86152', 'Augsburg', 'nick.scholl@hera.de', '0821-4748', 4),
	(30, 10030, 'Apollo KG', 'Nora', 'Vogt', 'Parkstr. 2', '28197', 'Bremen', 'nora.vogt@apollo.de', '0421-4950', 5);

-- Exportiere Struktur von Tabelle wws.lieferanten
CREATE TABLE IF NOT EXISTS `lieferanten` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `lieferantennr` int(11) NOT NULL,
  `firma` varchar(100) NOT NULL,
  `vorname` varchar(50) DEFAULT NULL,
  `nachname` varchar(50) DEFAULT NULL,
  `strasse` varchar(100) DEFAULT NULL,
  `plz` varchar(10) DEFAULT NULL,
  `ort` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `telefon` varchar(30) DEFAULT NULL,
  `mitarbeiter_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `kundennr` (`lieferantennr`),
  KEY `mitarbeiter_id` (`mitarbeiter_id`),
  CONSTRAINT `lieferanten_ibfk_1` FOREIGN KEY (`mitarbeiter_id`) REFERENCES `mitarbeiter` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_german2_ci COMMENT='Wir orientieren uns bei den Nummernkreisen für Kunden und Lieferanten am DATEV-Standard.\r\nDebitoren (Kunden) im Bereich 10.000 bis 69.999\r\nKreditoren (Lieferanten) im Bereich 70.000 bis 99.999';

-- Exportiere Daten aus Tabelle wws.lieferanten: ~10 rows (ungefähr)
DELETE FROM `lieferanten`;
INSERT INTO `lieferanten` (`id`, `lieferantennr`, `firma`, `vorname`, `nachname`, `strasse`, `plz`, `ort`, `email`, `telefon`, `mitarbeiter_id`) VALUES
	(1, 70001, 'SupplyOne GmbH', 'Karl', 'Mayer', 'Industriestr. 1', '22113', 'Hamburg', 'karl.mayer@supplyone.de', '040-5551', 1),
	(2, 70002, 'TechParts AG', 'Sandra', 'Voss', 'Werkstr. 12', '60486', 'Frankfurt', 'sandra.voss@techparts.de', '069-5552', 2),
	(3, 70003, 'LogiTrans KG', 'Uwe', 'Hartwig', 'Lagerweg 7', '70327', 'Stuttgart', 'uwe.hartwig@logitrans.de', '0711-5553', NULL),
	(4, 70004, 'MegaSupply GmbH', 'Heike', 'Scholz', 'Güterstr. 9', '90451', 'Nürnberg', 'heike.scholz@megasupply.de', '0911-5554', 4),
	(5, 70005, 'PrimeTrade Ltd.', 'Ralf', 'Bertram', 'Handelsweg 3', '30159', 'Hannover', 'ralf.bertram@primetrade.de', '0511-5555', 5),
	(6, 70006, 'NordImport GmbH', 'Mona', 'Baumann', 'Am Hafen 22', '28199', 'Bremen', 'mona.baumann@nordimport.de', '0421-5556', NULL),
	(7, 70007, 'WestSupply AG', 'Oliver', 'Kellner', 'Industriepark 14', '44147', 'Dortmund', 'oliver.kellner@westsupply.de', '0231-5557', 2),
	(8, 70008, 'SouthTrade GmbH', 'Eva', 'Pfeiffer', 'Gewerbering 8', '80339', 'München', 'eva.pfeiffer@southtrade.de', '089-5558', 3),
	(9, 70009, 'CentralParts KG', 'Stefan', 'König', 'Zentrumstr. 11', '50679', 'Köln', 'stefan.koenig@centralparts.de', '0221-5559', NULL),
	(10, 70010, 'EastComponents GmbH', 'Rita', 'Kramer', 'Ostring 5', '01099', 'Dresden', 'rita.kramer@eastcomponents.de', '0351-5560', 5);

-- Exportiere Struktur von Tabelle wws.mitarbeiter
CREATE TABLE IF NOT EXISTS `mitarbeiter` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `mitarbeiternr` int(11) NOT NULL,
  `vorname` varchar(50) NOT NULL,
  `nachname` varchar(50) NOT NULL,
  `abteilung` varchar(50) DEFAULT NULL,
  `vorgesetzter` int(11) DEFAULT NULL,
  `eintrittsdatum` date NOT NULL,
  `austrittsdatum` date DEFAULT NULL,
  `gehalt` decimal(13,2) DEFAULT NULL,
  `stundenlohn` decimal(13,2) DEFAULT NULL,
  `wochenstunden` int(11) DEFAULT NULL,
  `geschlecht` enum('m','w','d') NOT NULL,
  `interessen` set('Gartenarbeit','Sport & Fitness','Lesen','Fotografieren','Kochen & Backen','Reisen','Gaming/Computerspiele','Musik') DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `mitarbeiternr` (`mitarbeiternr`),
  KEY `vorgesetzter` (`vorgesetzter`),
  CONSTRAINT `mitarbeiter_ibfk_1` FOREIGN KEY (`vorgesetzter`) REFERENCES `mitarbeiter` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_german2_ci;

-- Exportiere Daten aus Tabelle wws.mitarbeiter: ~5 rows (ungefähr)
DELETE FROM `mitarbeiter`;
INSERT INTO `mitarbeiter` (`id`, `mitarbeiternr`, `vorname`, `nachname`, `abteilung`, `vorgesetzter`, `eintrittsdatum`, `austrittsdatum`, `gehalt`, `stundenlohn`, `wochenstunden`, `geschlecht`, `interessen`) VALUES
	(1, 2001, 'Max', 'Müller', 'Vertrieb', NULL, '2021-03-01', NULL, 3200.00, NULL, NULL, 'm', 'Reisen,Musik'),
	(2, 2002, 'Anna', 'Schneider', 'Marketing', 1, '2022-07-01', NULL, 3200.00, NULL, NULL, 'w', 'Lesen,Kochen & Backen'),
	(3, 2003, 'Jonas', 'Weber', 'IT', 1, '2023-01-01', NULL, NULL, 15.00, 40, 'm', 'Sport & Fitness,Gaming/Computerspiele'),
	(4, 2004, 'Laura', 'Berg', 'Produktion', 2, '2022-11-01', NULL, NULL, 16.00, 40, 'w', 'Fotografieren,Reisen'),
	(5, 2005, 'David', 'Klein', 'Logistik', 3, '2023-05-01', NULL, NULL, 17.00, 20, 'm', 'Gartenarbeit,Sport & Fitness');

-- Exportiere Struktur von Prozedur wws.sp_artikel_aktualisieren
DELIMITER //
CREATE PROCEDURE `sp_artikel_aktualisieren`(
    IN  p_artikel_id      INT,
    IN  p_bezeichnung     VARCHAR(255),   -- NULL = keine Änderung
    IN  p_preis           DECIMAL(10,2),  -- NULL = keine Änderung
    IN  p_warengruppe_id  INT,            -- NULL = keine Änderung
    IN  p_lieferant_id    INT,            -- NULL = keine Änderung
    IN  p_geaendert_von   VARCHAR(100)
)
BEGIN
    DECLARE v_alt_bezeichnung  VARCHAR(255);
    DECLARE v_alt_preis        DECIMAL(10,2);
    DECLARE v_alt_wg_id        INT;
    DECLARE v_alt_lief_id      INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Aktuelle Werte lesen
    SELECT bezeichnung, preis, warengruppe_id, lieferant_id
    INTO   v_alt_bezeichnung, v_alt_preis, v_alt_wg_id, v_alt_lief_id
    FROM   wws.artikel
    WHERE  id = p_artikel_id
    FOR UPDATE;

    -- Bezeichnung
    IF p_bezeichnung IS NOT NULL AND p_bezeichnung <> v_alt_bezeichnung THEN
        UPDATE wws.artikel SET bezeichnung = p_bezeichnung WHERE id = p_artikel_id;
        INSERT INTO wws.artikel_audit (artikel_id, spalte_name, alter_wert, neuer_wert, geändert_am, geändert_von)
        VALUES (p_artikel_id, 'bezeichnung', v_alt_bezeichnung, p_bezeichnung, NOW(), p_geaendert_von);
    END IF;

    -- Preis
    IF p_preis IS NOT NULL AND p_preis <> v_alt_preis THEN
        UPDATE wws.artikel SET preis = p_preis WHERE id = p_artikel_id;
        INSERT INTO wws.artikel_audit (artikel_id, spalte_name, alter_wert, neuer_wert, geändert_am, geändert_von)
        VALUES (p_artikel_id, 'preis', v_alt_preis, p_preis, NOW(), p_geaendert_von);
    END IF;

    -- Warengruppe
    IF p_warengruppe_id IS NOT NULL AND p_warengruppe_id <> v_alt_wg_id THEN
        UPDATE wws.artikel SET warengruppe_id = p_warengruppe_id WHERE id = p_artikel_id;
        INSERT INTO wws.artikel_audit (artikel_id, spalte_name, alter_wert, neuer_wert, geändert_am, geändert_von)
        VALUES (p_artikel_id, 'warengruppe_id', v_alt_wg_id, p_warengruppe_id, NOW(), p_geaendert_von);
    END IF;

    -- Lieferant
    IF p_lieferant_id IS NOT NULL AND p_lieferant_id <> v_alt_lief_id THEN
        UPDATE wws.artikel SET lieferant_id = p_lieferant_id WHERE id = p_artikel_id;
        INSERT INTO wws.artikel_audit (artikel_id, spalte_name, alter_wert, neuer_wert, geändert_am, geändert_von)
        VALUES (p_artikel_id, 'lieferant_id', v_alt_lief_id, p_lieferant_id, NOW(), p_geaendert_von);
    END IF;

    COMMIT;
END//
DELIMITER ;

-- Exportiere Struktur von Prozedur wws.sp_artikel_details
DELIMITER //
CREATE PROCEDURE `sp_artikel_details`(
    IN  p_artikel_id INT     -- Pflichtparameter
)
BEGIN
    -- Stammdaten
    SELECT
        a.id,
        a.artikelnr,
        a.bezeichnung,
        a.preis,
        wg.warengruppennr,
        wg.bezeichnung  AS warengruppe,
        l.lieferantennr,
        l.firma         AS lieferant_firma,
        CONCAT(l.vorname, ' ', l.nachname) AS lieferant_kontakt,
        l.email         AS lieferant_email,
        l.telefon       AS lieferant_telefon
    FROM wws.artikel a
    LEFT JOIN wws.warengruppen wg ON wg.id = a.warengruppe_id
    LEFT JOIN wws.lieferanten  l  ON l.id  = a.lieferant_id
    WHERE a.id = p_artikel_id;

    -- Änderungshistorie
    SELECT
        aa.id,
        aa.spalte_name,
        aa.alter_wert,
        aa.neuer_wert,
        aa.geändert_am,
        aa.geändert_von
    FROM wws.artikel_audit aa
    WHERE aa.artikel_id = p_artikel_id
    ORDER BY aa.geändert_am DESC;
END//
DELIMITER ;

-- Exportiere Struktur von Prozedur wws.sp_artikel_suchen
DELIMITER //
CREATE PROCEDURE `sp_artikel_suchen`(
	IN `p_suchbegriff` VARCHAR(255),
	IN `p_warengruppe_id` INT,
	IN `p_lieferant_id` INT
)
BEGIN
	SET NAMES utf8mb4 COLLATE utf8mb4_german2_ci;	
    SELECT
        a.id,
        a.artikelnr,
        a.bezeichnung,
        a.preis,
        wg.bezeichnung  AS warengruppe,
        l.firma         AS lieferant_firma,
        l.vorname       AS lieferant_vorname,
        l.nachname      AS lieferant_nachname
    FROM wws.artikel a
    LEFT JOIN wws.warengruppen wg ON wg.id = a.warengruppe_id
    LEFT JOIN wws.lieferanten  l  ON l.id  = a.lieferant_id
    WHERE
        (p_suchbegriff   IS NULL OR a.bezeichnung LIKE CONCAT('%', p_suchbegriff, '%'))
        AND (p_warengruppe_id IS NULL OR a.warengruppe_id = p_warengruppe_id)
        AND (p_lieferant_id   IS NULL OR a.lieferant_id   = p_lieferant_id)
    ORDER BY a.artikelnr;
END//
DELIMITER ;

-- Exportiere Struktur von Prozedur wws.sp_artikel_umsatz
DELIMITER //
CREATE PROCEDURE `sp_artikel_umsatz`(
	IN `p_datum_von` DATE,
	IN `p_datum_bis` DATE,
	IN `p_warengruppe_id` INT,
	IN `p_belegart` VARCHAR(10)
)
BEGIN
	SET NAMES utf8mb4 COLLATE utf8mb4_german2_ci;	
    SELECT
        a.artikelnr,
        a.bezeichnung,
        wg.bezeichnung          AS warengruppe,
        SUM(bp.menge)           AS verkaufte_menge,
        AVG(bp.einzelpreis)     AS durchschnittspreis,
        SUM(bp.menge * bp.einzelpreis) AS umsatz_brutto
    FROM wws.belegpositionen bp
    JOIN wws.belege   b  ON b.id  = bp.beleg_id
    JOIN wws.artikel  a  ON a.id  = bp.artikel_id
    LEFT JOIN wws.warengruppen wg ON wg.id = a.warengruppe_id
    WHERE
        b.belegdatum BETWEEN p_datum_von AND p_datum_bis
        AND (p_belegart       IS NULL OR b.belegart       = p_belegart)
        AND (p_warengruppe_id IS NULL OR a.warengruppe_id = p_warengruppe_id)
    GROUP BY a.id, a.artikelnr, a.bezeichnung, wg.bezeichnung
    ORDER BY umsatz_brutto DESC;
END//
DELIMITER ;

-- Exportiere Struktur von Prozedur wws.sp_erhoehe_gehalt
DELIMITER //
CREATE PROCEDURE `sp_erhoehe_gehalt`(
	IN `mitarbeiter_id` INT,
	IN `erhoehungsbetrag` DECIMAL(20,6)
)
BEGIN
    -- Prüfen ob der Mitarbeiter existiert
    IF NOT EXISTS (
        SELECT 1 FROM mitarbeiter WHERE id = mitarbeiter_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Mitarbeiter nicht gefunden';
    END IF;

    -- Betrag muss positiv sein
    IF erhoehungsbetrag <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erhöhungsbetrag muss größer als 0 sein';
    END IF;

    -- Gehalt aktualisieren
    UPDATE mitarbeiter
    SET    gehalt = gehalt + erhoehungsbetrag
    WHERE  id = mitarbeiter_id;

    -- Rückmeldung: neues Gehalt ausgeben
    SELECT
        id,
        vorname,
        nachname,
        gehalt AS neues_gehalt
    FROM  mitarbeiter
    WHERE id = mitarbeiter_id;
END//
DELIMITER ;

-- Exportiere Struktur von Prozedur wws.sp_lieferant_artikel_liste
DELIMITER //
CREATE PROCEDURE `sp_lieferant_artikel_liste`(
    IN  p_lieferant_id  INT,
    IN  p_preis_min     DECIMAL(10,2),  -- NULL = kein Unterfilter
    IN  p_preis_max     DECIMAL(10,2)   -- NULL = kein Oberfilter
)
BEGIN
    SELECT
        l.lieferantennr,
        l.firma,
        a.artikelnr,
        a.bezeichnung,
        a.preis,
        wg.bezeichnung AS warengruppe
    FROM wws.artikel a
    JOIN wws.lieferanten  l  ON l.id  = a.lieferant_id
    LEFT JOIN wws.warengruppen wg ON wg.id = a.warengruppe_id
    WHERE
        a.lieferant_id = p_lieferant_id
        AND (p_preis_min IS NULL OR a.preis >= p_preis_min)
        AND (p_preis_max IS NULL OR a.preis <= p_preis_max)
    ORDER BY a.preis;
END//
DELIMITER ;

-- Exportiere Struktur von View wws.v_beleg_summen
-- Erstelle temporäre Tabelle, um View-Abhängigkeiten zuvorzukommen
CREATE TABLE `v_beleg_summen` (
	`Beleg Nr` VARCHAR(1) NULL COLLATE 'utf8mb4_uca1400_ai_ci',
	`Beleg Datum` DATE NOT NULL,
	`Empfänger` VARCHAR(1) NULL COLLATE 'utf8mb4_german2_ci',
	`Gesamt Betrag netto` DECIMAL(42,2) NULL,
	`Gesamt Betrag brutto` DECIMAL(44,2) NULL
);

-- Exportiere Struktur von View wws.v_kunden_telefonliste
-- Erstelle temporäre Tabelle, um View-Abhängigkeiten zuvorzukommen
CREATE TABLE `v_kunden_telefonliste` (
	`Kunde` VARCHAR(1) NULL COLLATE 'utf8mb4_german2_ci',
	`Ansprechpartner` VARCHAR(1) NULL COLLATE 'utf8mb4_german2_ci',
	`Telefon` VARCHAR(1) NULL COLLATE 'utf8mb4_german2_ci'
);

-- Exportiere Struktur von View wws.v_mitarbeiter_org
-- Erstelle temporäre Tabelle, um View-Abhängigkeiten zuvorzukommen
CREATE TABLE `v_mitarbeiter_org` (
	`Mitarbeiter` VARCHAR(1) NOT NULL COLLATE 'utf8mb4_german2_ci',
	`Vorgesetzter` VARCHAR(1) NOT NULL COLLATE 'utf8mb4_german2_ci',
	`Abteilung` VARCHAR(1) NULL COLLATE 'utf8mb4_german2_ci'
);

-- Exportiere Struktur von Tabelle wws.warengruppen
CREATE TABLE IF NOT EXISTS `warengruppen` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `warengruppennr` int(11) NOT NULL,
  `bezeichnung` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `warengruppennr` (`warengruppennr`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_german2_ci;

-- Exportiere Daten aus Tabelle wws.warengruppen: ~5 rows (ungefähr)
DELETE FROM `warengruppen`;
INSERT INTO `warengruppen` (`id`, `warengruppennr`, `bezeichnung`) VALUES
	(1, 1001, 'Elektronik'),
	(2, 1002, 'Haushalt'),
	(3, 1003, 'Bürobedarf'),
	(4, 1004, 'Sport & Freizeit'),
	(5, 1005, 'Lebensmittel');

-- Exportiere Struktur von Trigger wws.tr_artikel_preis_audit
SET @OLDTMP_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,STRICT_ALL_TABLES';
DELIMITER //
CREATE TRIGGER `tr_artikel_preis_audit` AFTER UPDATE ON `artikel` FOR EACH ROW BEGIN
    IF OLD.preis <> NEW.preis THEN
        INSERT INTO wws.artikel_audit 
        (artikel_id, spalte_name, alter_wert, neuer_wert, geändert_von)
        VALUES 
        (OLD.id, 'preis', OLD.preis, NEW.preis, USER());
    END IF;
END//
DELIMITER ;
SET SQL_MODE=@OLDTMP_SQL_MODE;

-- Entferne temporäre Tabelle und erstelle die eigentliche View
DROP TABLE IF EXISTS `v_beleg_summen`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_beleg_summen` AS SELECT ifnull(b.belegnr, 'Gesamt:') AS 'Beleg Nr',
       b.belegdatum AS 'Beleg Datum',
       k.firma AS 'Empfänger',
       SUM(bp.menge * bp.einzelpreis) AS 'Gesamt Betrag netto',
       round(SUM(bp.menge * bp.einzelpreis) * 1.19, 2) AS 'Gesamt Betrag brutto'
FROM wws.belege b
JOIN wws.kunden k ON b.kunden_id = k.id
JOIN wws.belegpositionen bp ON b.id = bp.beleg_id
WHERE (b.belegart = 'Rechnung')
  AND (b.belegdatum BETWEEN '2024-02-01' AND '2024-02-28')
GROUP BY b.belegnr WITH ROLLUP 
;

-- Entferne temporäre Tabelle und erstelle die eigentliche View
DROP TABLE IF EXISTS `v_kunden_telefonliste`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_kunden_telefonliste` AS SELECT k.firma AS 'Kunde',
       CONCAT(k.vorname, ' ', k.nachname) AS 'Ansprechpartner',
       k.telefon AS 'Telefon'
FROM wws.kunden k
ORDER BY k.firma 
;

-- Entferne temporäre Tabelle und erstelle die eigentliche View
DROP TABLE IF EXISTS `v_mitarbeiter_org`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_mitarbeiter_org` AS SELECT m.nachname AS 'Mitarbeiter',
       ifnull(v.nachname, 'Chef') AS 'Vorgesetzter',
       m.abteilung AS 'Abteilung'
FROM wws.mitarbeiter m
LEFT JOIN wws.mitarbeiter v ON m.vorgesetzter = v.id 
;

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
