-- Einsatztag 08: CSV-Import, Datenkontrolle und Stored Procedure
-- Wähle in phpMyAdmin die Datenbank wws. Kopiere die Blöcke einzeln
-- in den Reiter SQL und führe sie in der angegebenen Reihenfolge aus.

-- Block 1: Vor dem CSV-Import nur die Übungstabelle anlegen.
CREATE TABLE IF NOT EXISTS tag08_usgs_beben (
    event_id VARCHAR(24) PRIMARY KEY,
    zeit_utc DATETIME(3) NOT NULL,
    magnitude DECIMAL(3,1) NOT NULL,
    ort VARCHAR(160) NOT NULL
);

-- Jetzt in phpMyAdmin die Tabelle tag08_usgs_beben öffnen.
-- Über Importieren die CSV-Kopie ohne Kopfzeile als UTF-8 laden.
-- Spaltentrennzeichen ist ein Komma, Einschlusszeichen ein doppeltes
-- Anführungszeichen. Danach im Reiter SQL mit Block 2 fortfahren.

-- Block 2: Nach dem Import Anzahl und höchste Magnitude kontrollieren.
-- Erwartet werden fünf Zeilen und eine maximale Magnitude von 6,8.
SELECT COUNT(*) AS anzahl, MAX(magnitude) AS staerkstes_beben
FROM tag08_usgs_beben;

-- Führe für den Export nur diese zweite SELECT-Abfrage einzeln aus.
-- Unter dem Ergebnis Exportieren wählen und die CSV herunterladen.
-- Erwartet werden zwei Datenzeilen und drei Spalten.
SELECT event_id, magnitude, ort
FROM tag08_usgs_beben
WHERE magnitude >= 5.5
ORDER BY magnitude DESC, event_id;

-- Block 3: Stored Procedure zum Zählen der Belege eines Kunden anlegen.
-- Der Parameter p_kunden_id bezeichnet die interne Kunden-ID.
CREATE OR REPLACE PROCEDURE tag08_belege_pro_kunde(IN p_kunden_id INT)
SELECT k.kundennr, k.firma, COUNT(b.id) AS anzahl_belege
FROM kunden AS k
LEFT JOIN belege AS b ON k.id = b.kunden_id
WHERE k.id = p_kunden_id
GROUP BY k.id, k.kundennr, k.firma;

-- Block 4: Die Prozedur für zwei verschiedene Kunden aufrufen.
-- Im frischen WWS-Datenstand sind es drei beziehungsweise null Belege.
CALL tag08_belege_pro_kunde(16);
CALL tag08_belege_pro_kunde(17);
