# Datenbanken und SQL 2

Hier findest du die Praxisbeispiele für den DB2-Unterricht. Zu jedem Beispiel gehören eine kurze Anleitung und die Dateien für den eigenen Portainer-Stack.

## Labor vorbereiten

1. Lade dieses Repository über **Code → Download ZIP** herunter und entpacke es. Darin findest du die Stack-Dateien und die Ordner zum Kopieren auf deine VM.
2. Starte mit der [Gesamtanleitung für Debian, Docker, Portainer und MariaDB](00-anleitung-debian-docker-portainer.md). Steht deine Docker-VM bereits, spring direkt zur [SMB-Freigabe in der Gesamtanleitung](00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten).
3. Wähle unten ein Beispiel. Seine Anleitung zeigt dir, welche Dateien du in die Freigabe kopierst und wann du den Stack in Portainer startest.

Du öffnest Portainer unter [docker.local:9443](https://docker.local:9443/). Für Projekte mit PHP-Dateien oder SQL-Dump kopierst du die benötigten Dateien über die SMB-Freigabe `\\docker.local\docker`. Die Anleitung zum jeweiligen Stack zeigt dir den Zielordner und die Variablen für dein eigenes Passwort.

## Beispiele

| Beispiel | Was du ausprobierst | Adresse im Labor |
|---|---|---|
| [MariaDB und phpMyAdmin](00-anleitung-debian-docker-portainer.md#mariadb-und-phpmyadmin-im-portainer-webeditor-einfügen) | Erste Tabellen und JOINs in der Datenbank `db2` | `http://docker.local:8080/` |
| [Speisekarte](Speisekarte/README.md) | Kategorien und Gerichte verknüpfen, Preise ändern, `COMMIT` und `ROLLBACK` testen | `http://docker.local:8090/`, phpMyAdmin `8091` |
| [Mitarbeiter-Login](Mitarbeiter-Login/README.md) | Mitarbeitende anlegen, bearbeiten, archivieren und wiederherstellen | `http://docker.local:8095/` |
| [Zeiterfassung](Zeiterfassung/README.md) | Mitarbeitende, Tätigkeiten und Zeitbuchungen miteinander verknüpfen | `http://docker.local:8100/` |
| [PHP-Fundbüro](PHP-Fundbuero/README.md) | Schritt für Schritt verfolgen, wie eine Formulareingabe in MariaDB landet | `http://docker.local:8105/`, phpMyAdmin `8106` |
| [Warenwirtschaft `wws`](wws/README.md) | [JOIN-Übungen mit Lösungen](wws/01-join-aufgaben-mit-loesungen.md) bearbeiten und bei Bedarf ein [Cron-Backup einrichten](wws/README.md#optionales-cron-backup-im-stack). | `http://docker.local:8110/` |
| [Witze-API](api/README.md) | Mit PHP zehn Witze aus MariaDB als JSON, XML oder CSV abrufen | `http://docker.local:8115/` |
| [NoSQL mit MongoDB](NoSQL/README.md) | Artikeldokumente anlegen, abfragen und ändern | MongoDB-Shell und [DbGate im Browser](http://docker.local:8120/) |

Die Beispiele sind für deine eigene Unterrichts-VM gedacht. Du kannst sie einzeln bereitstellen. Die Daten jedes Stacks bleiben in seinem eigenen Docker-Volume gespeichert.

## Tag 08 CSV und Stored Procedure

- [Praxisblatt zu CSV-Import, Export und Stored Procedure](wws/tag08/03-praxis-csv-import-und-procedure.md)
- [CSV-Datei mit den fünf Messungen](wws/tag08/Dateien/usgs-beben-japan-2025-01.csv)
- [SQL-Befehle in vier Blöcken](wws/tag08/01-sql-befehle.sql)

## Handouts zum Herunterladen

| Handout | Word | PDF |
|---|---|---|
| Gesamtanleitung für Debian, Docker, Portainer und SMB | [DOCX](00-anleitung-debian-docker-portainer.docx) | [PDF](00-anleitung-debian-docker-portainer.pdf) |
| Die Speisekarte mit SQL pflegen | [DOCX](Speisekarte/02-handout-speisekarte.docx) | [PDF](Speisekarte/02-handout-speisekarte.pdf) |
| SQL-Übungen mit der Speisekarte | [DOCX](Speisekarte/03-handout-uebungen.docx) | [PDF](Speisekarte/03-handout-uebungen.pdf) |
| Wie PHP mit einer Datenbank arbeitet | [DOCX](PHP-Fundbuero/01-handout-php-und-datenbank.docx) | [PDF](PHP-Fundbuero/01-handout-php-und-datenbank.pdf) |
| Warenwirtschaft in Portainer starten | [DOCX](wws/README.docx) | [PDF](wws/README.pdf) |
| Tag 08 CSV importieren und SQL aufrufen | [DOCX](wws/tag08/03-praxis-csv-import-und-procedure.docx) | [PDF](wws/tag08/03-praxis-csv-import-und-procedure.pdf) |
| Witze per API abrufen | [DOCX](api/README.docx) | [PDF](api/README.pdf) |
| Artikel in MongoDB | [DOCX](NoSQL/README.docx) | [PDF](NoSQL/README.pdf) |
