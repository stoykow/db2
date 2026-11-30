---
lang: de-DE
title: "Warenwirtschaft starten"
subtitle: "Portainer-Praxis zu Tag 05"
module: "Datenbanken und SQL 2"
toc: false
---

Der Stack heißt **`wws`**. Die Datenbank heißt wie in den Originalfolien ebenfalls **`wws`**. Sie enthält die Originaltabellen mit Artikeln, Kunden, Belegen und Mitarbeitenden sowie die mitgelieferten Views, Prozeduren und den Trigger. Du arbeitest im Browser mit phpMyAdmin.

## Ordner auf die Docker-VM kopieren

Lade zuerst den WBS-Originaldump von Tag 05 aus den Kursunterlagen und speichere ihn als `01-wws.sql` im [Unterordner sql](sql/README.md). Starte dann deine Debian-VM mit Portainer. Öffne im Windows-Explorer `\\docker.local\docker` und kopiere den kompletten Ordner **`wws`** in die Freigabe. Die SQL-Datei muss vor dem Bereitstellen unter **`\\docker.local\docker\wws\sql\01-wws.sql`** liegen. Auf Debian entspricht das `/srv/docker/wws/sql/01-wws.sql`, dem Pfad aus dem Stack.

Falls die Freigabe noch fehlt, folge dem [SMB-Abschnitt der Gesamtanleitung](../00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten).

## Stack bereitstellen

1. Öffne [Portainer](https://docker.local:9443/), wähle **local** und öffne **Stacks → Add stack**.
2. Gib unter **Name** `wws` ein. Kopiere den Inhalt von [stack.yaml](stack.yaml) in den **Web editor**.
3. Klicke unter **Environment variables** auf **Add environment variable**. Trage als **Name** `WWS_DB_PASSWORT` ein und unter **Value** ein eigenes Passwort. Klicke auf **Deploy the stack**. [Portainer-Dokumentation](https://docs.portainer.io/user/docker/stacks/add)
4. Sobald MariaDB bereit ist, öffne [phpMyAdmin](http://docker.local:8110/) und melde dich als **`wws_kurs`** mit dem Passwort aus Schritt 3 an. Wähle links **`wws`**.

MariaDB importiert deine SQL-Datei `01-wws.sql` beim ersten Start mit leerem Datenvolume automatisch. Nach einem Neustart bleiben deine Änderungen im Volume erhalten. Das Benutzerkonto `wws_kurs` hat Rechte innerhalb von `wws`. [MariaDB-Dokumentation zur Initialisierung](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables)

## Import prüfen und mit den Originalfolien starten

Öffne in der Datenbank `wws` oben den Reiter **SQL**. Diese Abfrage sollte im frischen Stack **5** liefern.

```sql
SELECT COUNT(*) AS anzahl_mitarbeitende
FROM mitarbeiter;
```

Für die Folien zum Self Join kannst du gleich diese Abfrage verwenden. `m` steht für die Person, deren Zeile wir lesen. `v` steht für die Führungskraft, deren Zeile wir in derselben Tabelle suchen.

```sql
SELECT
    CONCAT(m.vorname, ' ', m.nachname) AS mitarbeiter,
    CONCAT(v.vorname, ' ', v.nachname) AS vorgesetzter
FROM mitarbeiter AS m
LEFT JOIN mitarbeiter AS v ON m.vorgesetzter = v.id
ORDER BY m.mitarbeiternr;
```

Frisch importiert zeigt die Liste zum Beispiel **Anna Schneider** mit **Max Müller** als Vorgesetztem. Max Müller bleibt dank `LEFT JOIN` in der Liste. Bei ihm steht in der zweiten Spalte `NULL`.

Für die Folie zum View kannst du anschließend `SELECT * FROM v_mitarbeiter_org;` ausführen. Der Originaldump legt diesen View bereits an.

Falls der Stack beim Start meldet, dass der Dateipfad fehlt, prüfe zuerst den Ordner in der SMB-Freigabe. Meldet MariaDB einen Importfehler, öffne in Portainer beim Datenbankcontainer **Logs**. Ein automatischer Erstimport braucht ein leeres Datenvolume.

## Benutzer und Rechte üben

Für Übungen mit `CREATE USER`, `GRANT` und `REVOKE` öffne in Portainer beim MariaDB-Container **Console**. Das beim Erststart zufällig erzeugte Root-Passwort steht in den **Logs** des Containers in der Zeile `GENERATED ROOT PASSWORD`. Starte den SQL-Client in der Konsole mit dem folgenden Befehl und gib das Passwort erst bei der Abfrage ein.

```bash
mariadb -u root -p wws
```

## Quellen und Hilfsmittel

- Grundlage sind die WBS-Originalpräsentation von Tag 05 und der WBS-Originaldump.
- KI-Unterstützung bei der Erstellung der Anleitung und des Portainer-Stacks.
