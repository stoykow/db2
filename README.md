# Datenbanken und SQL 2

Hier findest du die Praxisbeispiele für den DB2-Unterricht. Zu jedem Beispiel gehören eine kurze Anleitung und die Dateien für den eigenen Portainer-Stack.

## Labor vorbereiten

- [Debian, Docker, Portainer und den ersten MariaDB-Stack einrichten](00-anleitung-debian-docker-portainer.md)
- [Die SMB-Freigabe für eine vorhandene Docker-VM nachrüsten](01-samba-docker-freigabe-nachruesten.md)

Du öffnest Portainer unter [docker.local:9443](https://docker.local:9443/). Für Projekte mit PHP-Dateien oder SQL-Dump kopierst du die benötigten Dateien über die SMB-Freigabe `\\docker.local\docker`. Die Anleitung zum jeweiligen Stack zeigt dir den Zielordner und die Variablen für dein eigenes Passwort.

## Beispiele

| Beispiel | Was du ausprobierst | Adresse im Labor |
|---|---|---|
| [MariaDB und phpMyAdmin](00-anleitung-debian-docker-portainer.md#mariadb-und-phpmyadmin-im-portainer-webeditor-einfügen) | Erste Tabellen und JOINs in der Datenbank `db2` | `http://docker.local:8080/` |
| [Speisekarte](Speisekarte/README.md) | Kategorien und Gerichte verknüpfen, Preise ändern, `COMMIT` und `ROLLBACK` testen | `http://docker.local:8090/`, phpMyAdmin `8091` |
| [Mitarbeiter-Login](Mitarbeiter-Login/README.md) | Mitarbeitende anlegen, bearbeiten, archivieren und wiederherstellen | `http://docker.local:8095/` |
| [Zeiterfassung](Zeiterfassung/README.md) | Mitarbeitende, Tätigkeiten und Zeitbuchungen miteinander verknüpfen | `http://docker.local:8100/` |
| [PHP-Fundbüro](PHP-Fundbuero/README.md) | Schritt für Schritt verfolgen, wie eine Formulareingabe in MariaDB landet | `http://docker.local:8105/`, phpMyAdmin `8106` |
| [Warenwirtschaft `wws`](wws/README.md) | Mit JOINs und Views arbeiten. Den Originaldump ergänzt du aus deinen Kursunterlagen. | `http://docker.local:8110/` |

Die Beispiele sind für deine eigene Unterrichts-VM gedacht. Du kannst sie einzeln bereitstellen. Die Daten jedes Stacks bleiben in seinem eigenen Docker-Volume gespeichert.
