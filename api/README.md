---
lang: de-DE
title: "Witze per API abrufen"
subtitle: "PHP und MariaDB in Portainer"
module: "Datenbanken und SQL 2"
toc: false
---

# Vom Datenbankeintrag zur JSON-Antwort

Du rufst eine Adresse im Browser auf. PHP verarbeitet die GET-Anfrage, liest die passenden Zeilen aus MariaDB und gibt sie als JSON zurück. Beim ersten Start legt MariaDB die Tabelle `witze` mit zehn Einträgen an.

## Den Stack in Portainer starten

1. Lade das Repository über **Code → Download ZIP** herunter und entpacke es. Öffne darin den Ordner `api`. Lege in der SMB-Freigabe `\\docker.local\docker` einen Ordner `api` an. Kopiere die beiden Ordner `html` und `sql` dort hinein. Wenn deine VM einen anderen Namen hat, verwende diesen Namen in der Netzwerkadresse. [Hilfe zur SMB-Freigabe](../00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten)
2. Prüfe, dass auf der Debian-VM die beiden Dateien wie unten liegen. Docker bindet sie aus diesen Pfaden in die Container ein.

```text
/srv/docker/api/html/index.php
/srv/docker/api/sql/01-witze.sql
```

3. Öffne Portainer im Browser unter `https://docker.local:9443/`. Wähle **Stacks → Add stack → Web editor**. Nenne den Stack `api` und kopiere den Inhalt der Stack-Datei in den Editor. [Stack-Datei öffnen](stack.yaml)
4. Wähle unter **Environment variables** den Punkt **Add environment variable**. Trage unter **Name** `API_DB_PASSWORT` und unter **Value** ein eigenes Passwort ein. Klicke **Deploy the stack**.

Beim ersten Start richtet MariaDB die Datenbank `witze_api` ein und führt die SQL-Datei aus. Der PHP-Container richtet den Datenbanktreiber ein. Bei der ersten Bereitstellung kann das kurz dauern. Prüfe unter **Containers**, ob der Datenbankcontainer als **healthy** und der Webcontainer als **running** angezeigt wird. In den Logs des Webcontainers siehst du, ob Apache gestartet ist. [MariaDB-Erststart](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables)

## Die API im Browser aufrufen

| Adresse im Labor | Was du bekommst |
|---|---|
| `http://docker.local:8115/` | JSON mit `anzahl: 10` und der Liste `witze` |
| `http://docker.local:8115/?id=3` | Den Witz mit der ID 3 |
| `http://docker.local:8115/?id=999` | Status 404 mit einer Fehlermeldung im JSON |
| `http://docker.local:8115/?id=abc` | Status 400, weil `abc` keine gültige ID ist |

Für die zweite Anfrage beginnt die Antwort mit `"id": 3`. Daneben stehen `frage` und `pointe`. Hinter dem Fragezeichen wählst du mit dem Parameter `id` einen bestimmten Eintrag.

## Anfragen mit curl wiederholen

Öffne unter Windows die **Eingabeaufforderung (CMD)**. Mit `-i` zeigt curl zusätzlich zur Antwort auch den HTTP-Status und die Header an. Führst du beide Befehle aus, siehst du **200 OK** und **404 Not Found**.

```cmd
curl.exe -i "http://docker.local:8115/?id=3"
curl.exe -i "http://docker.local:8115/?id=999"
```

Suche im Header nach `Content-Type: application/json`. Der Header beschreibt das Antwortformat. Nach der Leerzeile folgt der Body mit den Daten.

## So liest PHP den Witz aus der Tabelle

1. `filter_input` prüft die ID aus der URL. Fehlt der Parameter, liest PHP alle Witze.
2. `PDO` verbindet PHP mit dem MariaDB-Dienst `db` und führt das passende `SELECT` aus. Bei einer ID setzt `bindValue` die Zahl als Wert in die vorbereitete Abfrage ein.
3. `json_encode` wandelt das Ergebnis in JSON um. Der HTTP-Status zeigt, ob die Anfrage erfolgreich war.

| Was du ansehen kannst | Wo du es findest |
|---|---|
| Tabelle, Spalten und zehn Witze | [SQL-Datei](sql/01-witze.sql) |
| Anfrage, Datenbankabfrage und Antwort | [PHP-Skript](html/index.php) |

**Mini-Aufgabe.** Rufe die IDs 1 und 8 auf. Erkläre, welcher Teil der Adresse sich ändert und welche Felder in beiden Antworten vorkommen. Suche anschließend in der SQL-Datei die zur ID 8 passende Zeile. Prüfe mit `id=0`, welche Meldung eine ungültige ID auslöst.

**Daten nach einem Neustart.** MariaDB speichert sie im Docker-Volume `witze_daten`. Die SQL-Datei wird beim Start mit einem leeren Datenverzeichnis eingespielt. Wenn du das SQL später änderst, kannst du vorhandene Daten mit SQL gezielt aktualisieren.

## Quellen und Hilfsmittel

- [PHP-Dokumentation zu vorbereiteten PDO-Abfragen](https://www.php.net/manual/de/pdo.prepared-statements.php).
- KI-Unterstützung bei Erläuterungen, Beispieldaten und Programmcode.
