---
lang: de-DE
title: "Witze per API abrufen"
subtitle: "PHP und MariaDB in Portainer"
module: "Datenbanken und SQL 2"
toc: false
---

# Witze als JSON, XML oder CSV abrufen

PHP liest zehn Witze aus MariaDB. Beim Aufruf im Browser wählst du, welche Zeilen du in welchem Format erhältst.

## Den Stack in Portainer starten

1. Lade das Repository über **Code → Download ZIP** herunter und entpacke es. Kopiere `api/html` und `api/sql` nach `\\docker.local\docker\api`. Nutze bei Bedarf den Namen deiner VM statt `docker.local`. [Hilfe zur SMB-Freigabe](../00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten)
2. Prüfe im Windows-Explorer, ob die beiden Dateien unter diesen SMB-Pfaden liegen.

```text
\\docker.local\docker\api\html\index.php
\\docker.local\docker\api\sql\01-witze.sql
```

3. Öffne Portainer im Browser unter `https://docker.local:9443/`. Wähle **Stacks → Add stack → Web editor**. Nenne den Stack `api` und kopiere den Inhalt der Stack-Datei in den Editor. [Stack-Datei öffnen](stack.yaml)
4. Wähle unter **Environment variables** den Punkt **Add environment variable**. Trage unter **Name** `API_DB_PASSWORT` und unter **Value** ein eigenes Passwort ein. Klicke **Deploy the stack**.

Beim ersten Start legt MariaDB die Tabelle `witze` an und importiert zehn Einträge. PHP richtet den Datenbanktreiber ein. Warte, bis die Datenbank **healthy** ist und der Webcontainer in den Logs den Apache-Start meldet. [MariaDB-Erststart](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables)

**Stack läuft schon?** Ersetze in der SMB-Freigabe im Ordner `api/html` die Datei `index.php` durch die neue Fassung und lade die API-Adresse neu. [Aktuelles PHP-Skript](html/index.php)

## Die API im Browser aufrufen

Die Basisadresse lautet `http://docker.local:8115`. Hänge die folgenden Pfade an diese Adresse an. Mit `id` wählst du einen Witz und mit `typ` das Ausgabeformat. Ohne `typ` bekommst du JSON.

| Pfad | Was du bekommst |
|---|---|
| `/` oder `/?typ=json` | Zehn Witze als JSON |
| `/?typ=xml` | Zehn Witze als XML |
| `/?typ=csv` | Eine CSV-Datei mit Kopfzeile und zehn Datenzeilen |
| `/?id=3&typ=xml` | Witz 3 als XML |

Fehler erscheinen als JSON. Mit `/?typ=pdf` siehst du Status **400** für ein unbekanntes Format. Mit `/?id=999` siehst du **404**, weil es diese ID im Startbestand nicht gibt.

## Anfragen mit curl wiederholen

Öffne unter Windows die **Eingabeaufforderung (CMD)**. Mit `-i` siehst du den HTTP-Status und die Header vor der Antwort. Ruf denselben Witz in drei Formaten ab.

```cmd
curl.exe -i "http://docker.local:8115/?id=3"
curl.exe -i "http://docker.local:8115/?id=3&typ=xml"
curl.exe -i "http://docker.local:8115/?id=3&typ=csv"
```

Vergleiche `Content-Type`. Du siehst `application/json`, `application/xml` und `text/csv`. Nach der Leerzeile folgt der Body. CSV verwendet Kommas als Trennzeichen.

## So liest PHP den Witz aus der Tabelle

1. `filter_input` prüft die ID aus der URL. Fehlt der Parameter, liest PHP alle Witze.
2. `PDO` verbindet PHP mit dem MariaDB-Dienst `db` und führt das passende `SELECT` aus. Bei einer ID setzt `bindValue` die Zahl als Wert in die vorbereitete Abfrage ein.
3. PHP formatiert dieselben Zeilen passend zu `typ`. Dafür verwendet das Skript `json_encode`, `XMLWriter` oder `fputcsv`.

Zum Nachlesen gibt es die [SQL-Datei](sql/01-witze.sql) und das [PHP-Skript](html/index.php).

**Mini-Aufgabe.** Rufe den Witz mit ID 8 in allen drei Formaten ab. Zeige jeweils, wo `id`, `frage` und `pointe` stehen. Suche anschließend die Zeile mit der ID 8 in der SQL-Datei.

**Daten nach einem Neustart.** Das Volume `witze_daten` hält die Daten. MariaDB spielt die SQL-Datei beim Start mit leerem Datenverzeichnis ein.

## Quellen und Hilfsmittel

- [PHP-Dokumentation zu vorbereiteten PDO-Abfragen](https://www.php.net/manual/de/pdo.prepared-statements.php).
- [PHP XMLWriter](https://www.php.net/manual/de/book.xmlwriter.php) und [PHP fputcsv](https://www.php.net/manual/de/function.fputcsv.php).
- KI-Unterstützung bei Erläuterungen, Beispieldaten und Programmcode.
