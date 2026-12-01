# JOIN-Übungen mit der Warenwirtschaft

Öffne [phpMyAdmin für WWS](http://docker.local:8110/), melde dich als `wws_kurs` an und wähle links die Datenbank **`wws`**. Öffne dann den Reiter **SQL**. Falls dein Stack noch fehlt, findest du die Schritte in der [WWS-Anleitung](README.md).

Bearbeite die Aufgaben **1 bis 6**. Wenn du noch Zeit hast, probiere **7 bis 9** aus. Schreib jeweils zuerst deine eigene Abfrage und öffne dann die Lösung zum Vergleichen. Die Übungen lesen Daten. Die Kontrollwerte beziehen sich auf den frisch importierten WWS-Dump.

## 1. Artikel mit passender Warengruppe anzeigen

Zeige zu jedem Artikel mit passender Warengruppe die **Artikelnummer**, die **Artikelbezeichnung** und den **Namen der Warengruppe**. Sortiere nach Warengruppe und danach nach Artikelnummer.

**Tipp.** Die ID der Warengruppe steht in `artikel.warengruppe_id`.

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT a.artikelnr,
       a.bezeichnung AS artikel,
       w.bezeichnung AS warengruppe
FROM artikel AS a
INNER JOIN warengruppen AS w ON a.warengruppe_id = w.id
ORDER BY w.bezeichnung, a.artikelnr;
```

`INNER JOIN` übernimmt nur Artikel, für die eine passende Warengruppe gefunden wird. Die Aliase `a` und `w` sagen MariaDB, welche der beiden Spalten mit dem Namen `bezeichnung` gemeint ist. Im frischen Datenstand erscheinen **93 Artikel**.

</details>

## 2. Alle Artikel mit Lieferant anzeigen

Zeige **alle Artikel** mit Artikelnummer, Bezeichnung und Lieferantenfirma. Artikel ohne eingetragenen Lieferanten sollen in der Liste bleiben. Sortiere nach Artikelnummer. Schau dir an, was bei Artikeln ohne Lieferant in der letzten Spalte steht.

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT a.artikelnr, a.bezeichnung, l.firma AS lieferant
FROM artikel AS a
LEFT JOIN lieferanten AS l ON a.lieferant_id = l.id
ORDER BY a.artikelnr;
```

Die linke Tabelle ist `artikel`. Bei einem fehlenden Lieferanten bleibt die Artikelzeile erhalten. Im frischen Datenstand siehst du **100 Artikel**, davon **4 mit `NULL`** in der Spalte `lieferant`.

</details>

## 3. Kunden ohne Belege finden

Welche Kunden haben **keinen einzigen Beleg**? Zeige nur deren Kundennummer und Firma. Sortiere nach Kundennummer.

**Tipp.** Starte mit allen Kunden und prüfe nach der Verknüpfung, bei welchen Kunden die ID des Belegs fehlt.

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT k.kundennr, k.firma
FROM kunden AS k
LEFT JOIN belege AS b ON k.id = b.kunden_id
WHERE b.id IS NULL
ORDER BY k.kundennr;
```

Der `LEFT JOIN` lässt Kunden ohne Belege in der Liste. `WHERE b.id IS NULL` wählt genau diese Zeilen aus. Im frischen Datenstand sind es **2 Kunden**.

</details>

## 4. Mitarbeitende und ihre Führungskräfte zuordnen

Zeige die Mitarbeiternummer und den vollständigen Namen aller Mitarbeitenden. Gib daneben den vollständigen Namen der jeweiligen Führungskraft aus. Steht keine Führungskraft in der Tabelle, soll **Keine Führungskraft** erscheinen.

**Tipp.** Die Spalte `vorgesetzter` verweist auf eine andere `id` in derselben Tabelle `mitarbeiter`.

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT m.mitarbeiternr,
       CONCAT(m.vorname, ' ', m.nachname) AS mitarbeiter,
       COALESCE(CONCAT(v.vorname, ' ', v.nachname),
                'Keine Führungskraft') AS fuehrungskraft
FROM mitarbeiter AS m
LEFT JOIN mitarbeiter AS v ON m.vorgesetzter = v.id
ORDER BY m.mitarbeiternr;
```

Hier liest du dieselbe Tabelle in zwei Rollen. Das nennt man einen **Self Join**. `CONCAT()` setzt den Namen zusammen. `COALESCE()` liefert bei `NULL` den Ersatztext. Im frischen Datenstand bleiben alle **5 Mitarbeitenden** sichtbar.

</details>

## 5. Belege je Kunde zählen

Zeige pro Kunde genau **eine Zeile** mit Kundennummer, Firma und Anzahl der Belege. Kunden ohne Belege sollen mit der Anzahl **0** erscheinen. Sortiere so, dass die höchste Anzahl zuerst kommt.

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT k.kundennr, k.firma, COUNT(b.id) AS anzahl_belege
FROM kunden AS k
LEFT JOIN belege AS b ON k.id = b.kunden_id
GROUP BY k.id, k.kundennr, k.firma
ORDER BY anzahl_belege DESC, k.kundennr;
```

`GROUP BY` fasst die Zeilen je Kunde zusammen. `COUNT(b.id)` zählt nur Belege mit vorhandener ID. `COUNT(*)` würde auch die erhaltene Zeile eines Kunden ohne Beleg mitzählen. Die Abfrage liefert **30 Kunden**, davon **2 mit 0 Belegen**.

</details>

## 6. Rechnungen mit Kunden und Zuständigen anzeigen

Erstelle eine Liste mit **Belegnummer**, **Datum**, **Kundenfirma** und **vollständigem Namen der zuständigen Person**. Zeige nur Rechnungen, bei denen Kunde und zuständige Person zugeordnet sind. Sortiere nach Datum und Belegnummer.

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT b.belegnr, b.belegdatum, k.firma AS kunde,
       CONCAT(m.vorname, ' ', m.nachname) AS zustaendig
FROM belege AS b
INNER JOIN kunden AS k ON b.kunden_id = k.id
INNER JOIN mitarbeiter AS m ON b.mitarbeiter_id = m.id
WHERE b.belegart = 'Rechnung'
ORDER BY b.belegdatum, b.belegnr;
```

Die Belegtabelle verbindet hier drei Informationen. `kunden_id` führt zur Kundenfirma, `mitarbeiter_id` zur zuständigen Person und `belegart` schränkt die Liste auf Rechnungen ein. Im frischen Datenstand haben **16 der 18 Rechnungen** beide Zuordnungen.

</details>

## 7. Zusatzaufgabe Rechnungen je Kunde zählen

Baue Aufgabe 5 so um, dass du **nur Rechnungen** zählst. Alle Kunden sollen sichtbar bleiben, auch Kunden, die bisher ausschließlich Angebote oder Aufträge haben. Überlege, wo die Bedingung für die Belegart stehen muss.

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT k.kundennr, k.firma, COUNT(b.id) AS anzahl_rechnungen
FROM kunden AS k
LEFT JOIN belege AS b
  ON k.id = b.kunden_id
 AND b.belegart = 'Rechnung'
GROUP BY k.id, k.kundennr, k.firma
ORDER BY anzahl_rechnungen DESC, k.kundennr;
```

Die Bedingung in `ON` entscheidet, welche Belege zugeordnet werden. Die Kundenliste zeigt weiterhin **30 Kunden**, davon **15 mit 0 Rechnungen**. Schreibst du die Bedingung stattdessen in `WHERE`, bleiben **15 Kunden** mit mindestens einer Rechnung sichtbar.

</details>

## 8. Zusatzaufgabe Rechnungsbeträge berechnen

Zeige pro Rechnung die Belegnummer, die Kundenfirma und die **Summe der Positionen**. Eine Position zählt mit **Menge mal Einzelpreis**. Zeige nur Rechnungen, die einen zugeordneten Kunden und mindestens eine Position haben. Sortiere die größten Beträge nach oben.

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT b.belegnr, k.firma,
       SUM(p.menge * p.einzelpreis) AS rechnungsbetrag
FROM belege AS b
INNER JOIN kunden AS k ON b.kunden_id = k.id
INNER JOIN belegpositionen AS p ON b.id = p.beleg_id
WHERE b.belegart = 'Rechnung'
GROUP BY b.id, b.belegnr, k.firma
ORDER BY rechnungsbetrag DESC, b.belegnr;
```

Der JOIN mit `belegpositionen` liefert zunächst eine Zeile pro Position. `SUM()` addiert die Positionsbeträge je Rechnung. Für den Betrag gilt der auf der Position gespeicherte Einzelpreis. Das Ergebnis enthält **18 Rechnungen**.

</details>

## 9. Zusatzaufgabe Kunden mit mindestens drei Belegen finden

Verwende deine Abfrage aus Aufgabe 5 und zeige nur Kunden mit **mindestens drei Belegen**. An welcher Stelle filterst du nach der Beleganzahl?

<details>
<summary>Lösung anzeigen</summary>

```sql
SELECT k.kundennr, k.firma, COUNT(b.id) AS anzahl_belege
FROM kunden AS k
LEFT JOIN belege AS b ON k.id = b.kunden_id
GROUP BY k.id, k.kundennr, k.firma
HAVING COUNT(b.id) >= 3
ORDER BY anzahl_belege DESC, k.kundennr;
```

`HAVING` filtert nach dem Gruppieren. Die Abfrage zeigt im frischen Datenstand **2 Kunden mit jeweils 3 Belegen**.

</details>

## Ergebnis festhalten

Speichere deine Abfragen für die Aufgaben 3, 5 und 6 in einer SQL-Datei. Schreibe in einem Kommentar dazu, warum Aufgabe 3 einen `LEFT JOIN` braucht und was in Aufgabe 5 mit `COUNT(*)` anders wäre.

Die Aufgaben verwenden die WWS-Übungsdatenbank aus Tag 05. KI hat beim Formulieren der Übungen und beim Prüfen der SQL-Lösungen unterstützt.
