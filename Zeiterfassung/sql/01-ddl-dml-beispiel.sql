-- Zeiterfassung: Eine Testbuchung aus drei zusammengehörigen Tabellen aufbauen.
-- Öffne zuerst die Webseite, damit PHP die Tabellen anlegt.
-- Führe alle Blöcke in derselben MariaDB-Konsole aus, bis einschließlich ROLLBACK.
USE zeiterfassung;

-- 1. DDL ansehen. SHOW CREATE TABLE gibt die gespeicherte Tabellendefinition aus.
-- id ist der eindeutige Primärschlüssel. Eine Buchung verweist per Fremdschlüssel
-- auf einen Mitarbeiter und eine Tätigkeit. Schau dafür nach FOREIGN KEY.
SHOW CREATE TABLE zeit_mitarbeiter;
SHOW CREATE TABLE zeit_taetigkeit;
SHOW CREATE TABLE zeit_eintrag;

-- 2. Öffne eine Transaktion. Die Übungen ändern Daten vorläufig in dieser Sitzung.
-- ROLLBACK am Ende nimmt die Änderungen an den Zeilen wieder zurück.
START TRANSACTION;

-- 3. Erzeuge eine Test-Personalnummer mit einem Kennungsteil aus UUID().
-- CONCAT hängt DEMO- und den Anfang einer UUID aneinander.
-- SET speichert das Ergebnis in @demo_nr. Namen mit @ sind Sitzungsvariablen.
SET @demo_nr = CONCAT('DEMO-', LEFT(UUID(), 13));

-- 4. INSERT legt einen Mitarbeiter an. Die ID vergibt MariaDB automatisch.
-- LAST_INSERT_ID() liefert die eben vergebene ID. Sie wird für die Buchung gebraucht.
INSERT INTO zeit_mitarbeiter (personalnummer, vorname, nachname)
VALUES (@demo_nr, 'Alex', 'Beispiel');
SET @mitarbeiter_id = LAST_INSERT_ID();

-- 5. Lege eine Tätigkeit an und merke dir auch ihre ID.
INSERT INTO zeit_taetigkeit (bezeichnung)
VALUES (CONCAT('SQL-Übung ', @demo_nr));
SET @taetigkeit_id = LAST_INSERT_ID();

-- 6. Lege die Buchung an. Die beiden IDs sind Verweise auf die vorhandenen Zeilen.
-- Beginn 08:00 Uhr, Ende 10:00 Uhr und 15 Minuten Pause.
INSERT INTO zeit_eintrag (
    mitarbeiter_id, taetigkeit_id, datum, beginn, ende, pause_minuten
) VALUES (
    @mitarbeiter_id, @taetigkeit_id, '2026-11-26', '08:00:00', '10:00:00', 15
);
SET @eintrag_id = LAST_INSERT_ID();

-- 7. SELECT liest die Buchung. WHERE beschränkt die Ausgabe auf diese eine ID.
-- JOIN ergänzt den Namen aus zeit_mitarbeiter und die Bezeichnung aus zeit_taetigkeit.
-- Die Buchstaben z, m und t sind mit AS vergebene Kurznamen für die Tabellen.
-- TIMEDIFF berechnet Ende minus Beginn. TIME_TO_SEC macht daraus Sekunden.
-- DIV 60 ergibt ganze Minuten. Danach wird die Pause abgezogen.
-- CAST(... AS SIGNED) behandelt die Pause bei der Rechnung als vorzeichenbehaftete Zahl.
-- Erwartung: 120 Minuten Anwesenheit minus 15 Minuten Pause ergeben 105 Minuten.
SELECT m.vorname, m.nachname, t.bezeichnung, z.pause_minuten,
       TIME_TO_SEC(TIMEDIFF(z.ende, z.beginn)) DIV 60
           - CAST(z.pause_minuten AS SIGNED) AS netto_minuten
FROM zeit_eintrag AS z
JOIN zeit_mitarbeiter AS m ON m.id = z.mitarbeiter_id
JOIN zeit_taetigkeit AS t ON t.id = z.taetigkeit_id
WHERE z.id = @eintrag_id;

-- 8. UPDATE ändert einen vorhandenen Datensatz. WHERE begrenzt die Änderung
-- auf die Testbuchung. Mit 30 Minuten Pause bleiben 90 Minuten übrig.
UPDATE zeit_eintrag SET pause_minuten = 30 WHERE id = @eintrag_id;

SELECT pause_minuten,
       TIME_TO_SEC(TIMEDIFF(ende, beginn)) DIV 60
           - CAST(pause_minuten AS SIGNED) AS netto_minuten
FROM zeit_eintrag
WHERE id = @eintrag_id;

-- 9. ROLLBACK nimmt alle Übungsänderungen seit START TRANSACTION zurück.
-- Automatisch vergebene IDs können dabei Lücken behalten.
ROLLBACK;

-- COUNT(*) zählt passende Zeilen. Nach dem Zurücknehmen muss hier 0 stehen.
SELECT COUNT(*) AS uebungseintraege
FROM zeit_eintrag
WHERE id = @eintrag_id;
