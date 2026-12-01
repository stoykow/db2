---
lang: de-DE
title: "CSV importieren und SQL aufrufen"
subtitle: "Open Data und Stored Procedures"
module: "Datenbanken und SQL 2"
toc: false
---

# Öffentliche Messdaten prüfen

Du importierst fünf Erdbebenmessungen aus einem öffentlichen Katalog, kontrollierst das Ergebnis und speicherst einen gefilterten Export. Danach erstellst du in WWS eine Stored Procedure, die Belege je Kunde zählt. Plane etwa **40 bis 50 Minuten** ein.

Die [SQL-Datei zum Kopieren](01-sql-befehle.sql) enthält dieselben Befehle in vier Blöcken. Führe sie jeweils einzeln aus. Zwischen Block 1 und Block 2 importierst du die CSV in phpMyAdmin.

## CSV-Datei lesen

Lade die [mitgelieferte CSV-Datei](Dateien/usgs-beben-japan-2025-01.csv) über **Download raw file** herunter und öffne sie in einem Texteditor. Sie enthält fünf Messungen aus dem Raum Japan im Januar 2025. Die erste Zeile enthält die Spaltennamen. Das Komma trennt die Spalten. Die Ortsangaben stehen in Anführungszeichen, sodass das Komma im Ortsnamen zum Feld gehört. Die Uhrzeit ist in UTC und die Magnitude verwendet einen Dezimalpunkt.

Der USGS-Erdbebenkatalog stellt dieselben Messungen als CSV oder GeoJSON bereit. Der Übungsausschnitt übernimmt vier Felder und formatiert die Uhrzeit für MariaDB. Bei Open Data prüfst du neben dem Dateiformat auch Herausgeber, Herkunft und Nutzungsbedingungen. USGS-eigene Daten stehen in den USA in der Public Domain. [CSV-Quelle](https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&starttime=2025-01-01&endtime=2025-02-01&minlatitude=30&maxlatitude=46&minlongitude=129&maxlongitude=146&minmagnitude=5&limit=5&orderby=time-asc) · [USGS-Nutzungshinweise](https://www.usgs.gov/information-policies-and-instructions/copyrights-and-credits)

## Tabelle anlegen und CSV importieren

1. Öffne [phpMyAdmin für WWS](http://docker.local:8110/), melde dich als `wws_kurs` an und wähle links **wws**.
2. Öffne **SQL** und führe den folgenden Block aus. Er legt eine separate Übungstabelle für die externen Daten an.

```sql
CREATE TABLE IF NOT EXISTS tag08_usgs_beben (
    event_id VARCHAR(24) PRIMARY KEY,
    zeit_utc DATETIME(3) NOT NULL,
    magnitude DECIMAL(3,1) NOT NULL,
    ort VARCHAR(160) NOT NULL
);
```

3. Speichere im Texteditor eine Kopie als `usgs-beben-import.csv`. Entferne in der Kopie die erste Zeile mit den Spaltennamen. Die fünf Datenzeilen behalten ihre Reihenfolge und ihre Anführungszeichen.
4. Wähle links die Tabelle **tag08_usgs_beben** und oben **Importieren**. Wähle deine Kopie `usgs-beben-import.csv`.
5. Stelle das Format auf **CSV**. Lasse die Datei mit **UTF-8** lesen. Setze das Spaltentrennzeichen auf **Komma** und das Einschlusszeichen auf ein **doppeltes Anführungszeichen**. Die vier Felder stehen bereits in der Reihenfolge der Tabellenspalten. Starte den Import. [phpMyAdmin-Dokumentation](https://docs.phpmyadmin.net/en/latest/import_export.html)

Wenn du heute schon gemeinsam importiert hast, prüfe zuerst die Zeilenzahl. Die `event_id` ist eindeutig. Sind dieselben fünf Zeilen bereits vorhanden, kannst du direkt mit der Kontrolle weiterarbeiten.

## Daten prüfen und Ergebnis exportieren

```sql
SELECT COUNT(*) AS anzahl, MAX(magnitude) AS staerkstes_beben
FROM tag08_usgs_beben;

SELECT event_id, magnitude, ort
FROM tag08_usgs_beben
WHERE magnitude >= 5.5
ORDER BY magnitude DESC, event_id;
```

**Kontrolle.** Die Tabelle enthält **5 Zeilen**. Der höchste Wert ist **6,8**, und der Filter zeigt **2 Zeilen**. In der Spalte `ort` steht der vollständige Name einschließlich des Kommas.

Führe die zweite Abfrage einzeln aus. Wähle unter der Ergebnistabelle **Exportieren** und lade das Ergebnis als **CSV** herunter. Aktiviere beim Export die Spaltennamen in der ersten Zeile, falls die Option angeboten wird. Öffne den Download im Texteditor und prüfe, ob er **drei Spalten und zwei Datenzeilen** hat.

## Belege mit einer Stored Procedure zählen

Die Prozedur speichert eine Abfrage unter einem Namen. Die Kunden-ID gibst du beim Aufruf an. Der JOIN verwendet dieselbe Verbindung wie in der WWS-Übung zu Kunden und Belegen.

```sql
CREATE OR REPLACE PROCEDURE tag08_belege_pro_kunde(IN p_kunden_id INT)
SELECT k.kundennr, k.firma, COUNT(b.id) AS anzahl_belege
FROM kunden AS k
LEFT JOIN belege AS b ON k.id = b.kunden_id
WHERE k.id = p_kunden_id
GROUP BY k.id, k.kundennr, k.firma;
```

Öffne den SQL-Tab erneut und rufe die Prozedur zuerst für die interne Kunden-ID 16 und danach für 17 auf.

```sql
CALL tag08_belege_pro_kunde(16);
CALL tag08_belege_pro_kunde(17);
```

**Kontrolle.** Im frischen WWS-Datenstand bekommst du zuerst **3 Belege** und danach **0 Belege**. Der Kunde mit der internen ID 17 bleibt wegen `LEFT JOIN` sichtbar. Die interne `id` gehört in den Aufruf. Die Kundennummer erscheint als Teil des Ergebnisses.

## Zusatzaufgabe JSON lesen

Öffne die [API-Antwort zu denselben fünf Messungen](https://earthquake.usgs.gov/fdsnws/event/1/query?format=geojson&starttime=2025-01-01&endtime=2025-02-01&minlatitude=30&maxlatitude=46&minlongitude=129&maxlongitude=146&minmagnitude=5&limit=5&orderby=time-asc). Suche die Messung mit der ID `us6000pjny` und lies unter `properties` den Wert `mag`. Er sollte **6,8** sein.

## Abgabe

Gib die gefilterte CSV-Datei und die SQL-Abfragen mit den beiden `CALL`-Ergebnissen ab. Schreibe einen Satz dazu, wie du geprüft hast, dass das Komma im Ortsnamen korrekt importiert wurde.

## Quellen und Hilfsmittel

- [USGS-Erdbebenkatalog und API-Dokumentation](https://earthquake.usgs.gov/fdsnws/event/1/).
- WBS-Originalunterlagen Tag 06 und WWS-Übungsdatenbank.
- KI-Unterstützung bei der Strukturierung und der Prüfung der SQL-Abfragen.
