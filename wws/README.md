---
lang: de-DE
title: "Warenwirtschaft starten"
subtitle: "Portainer-Praxis zu Tag 05"
module: "Datenbanken und SQL 2"
toc: false
---

Der Stack heißt **`wws`**. Die Datenbank heißt wie in den Originalfolien ebenfalls **`wws`**. Sie enthält die Originaltabellen mit Artikeln, Kunden, Belegen und Mitarbeitenden sowie die mitgelieferten Views, Prozeduren und den Trigger. Du arbeitest im Browser mit phpMyAdmin.

## Ordner auf die Docker-VM kopieren

Das aktuelle GitHub-ZIP enthält den Dump bereits als `wws/sql/01-wws.sql`. Starte deine Debian-VM mit Portainer. Öffne im Windows-Explorer `\\docker.local\docker` und kopiere den kompletten Ordner **`wws`** in die Freigabe. Prüfe vor dem Bereitstellen, ob die Datei unter **`\\docker.local\docker\wws\sql\01-wws.sql`** liegt. Auf Debian entspricht das `/srv/docker/wws/sql/01-wws.sql`, dem Pfad aus dem Stack. [Hinweise zur SQL-Datei](sql/README.md)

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

## Optionales Cron-Backup im Stack

Auf den Originalfolien 17 bis 20 löst ein Zeitplan die Sicherung aus. Im Docker-Labor übernimmt das ein zusätzlicher Dienst namens `backup`. Cron startet darin täglich um **03:15 Uhr deutscher Zeit** den Befehl `mariadb-dump`. Der Container erreicht die Datenbank über den internen Dienstnamen `mariadb`. Der fertige SQL-Dump liegt auf Debian unter `/srv/docker/wws/backup` und ist in der eingerichteten SMB-Freigabe unter `\\docker.local\docker\wws\backup` erreichbar.

### Ordner und login.cnf vorbereiten

Führe auf Debian aus.

```bash
sudo install -d -m 0755 /srv/docker/wws/backup
sudo install -d -m 0700 /srv/wws-backup
sudo nano /srv/wws-backup/login.cnf
```

Trage in die neue Datei diese Zeilen ein. Ersetze den Platzhalter in den Anführungszeichen durch das aktuelle Passwort von `wws_kurs` aus `WWS_DB_PASSWORT`.

```ini
[client]
host=mariadb
protocol=tcp
user=wws_kurs
password="DEIN-AKTUELLES-DATENBANKPASSWORT"
```

Speichere mit **Strg + O**, **Enter**, **Strg + X**. Schränke den Zugriff anschließend ein. `login.cnf` enthält das Passwort im Klartext und bleibt außerhalb der SMB-Freigabe.

```bash
sudo chmod 0600 /srv/wws-backup/login.cnf
```

### Backup-Dienst in Portainer ergänzen

Öffne **Stacks → wws → Editor**. Füge den folgenden Block direkt **vor** der letzten, nicht eingerückten Zeile `volumes:` ein. Die Zeile `backup:` steht mit zwei Leerzeichen auf derselben Ebene wie `mariadb:` und `phpmyadmin:`. Klicke anschließend auf **Update the stack**.

```yaml
  backup:
    image: alpine:3.24
    restart: unless-stopped
    depends_on:
      mariadb:
        condition: service_healthy
    environment:
      TZ: Europe/Berlin
    volumes:
      - type: bind
        source: /srv/wws-backup/login.cnf
        target: /run/secrets/wws-login.cnf
        read_only: true
        bind:
          create_host_path: false
      - type: bind
        source: /srv/docker/wws/backup
        target: /backup
        bind:
          create_host_path: false
    command:
      - /bin/sh
      - -ec
      - |
        apk add --no-cache mariadb-client tzdata
        cat > /usr/local/bin/wws-backup <<'SH'
        #!/bin/sh
        set -eu
        umask 077
        stamp=$$(date +%Y-%m-%d_%H-%M-%S)
        tmp=$$(mktemp "/backup/.wws-$$stamp-XXXXXX")
        trap 'rm -f -- "$$tmp"' EXIT
        trap 'exit 1' HUP INT TERM
        mariadb-dump --defaults-file=/run/secrets/wws-login.cnf \
          --single-transaction --quick --no-tablespaces \
          --routines --events --triggers --databases wws > "$$tmp"
        test -s "$$tmp"
        name="$${tmp##*/}"
        datei="/backup/$${name#.}.sql"
        mv -- "$$tmp" "$$datei"
        printf 'WWS-Sicherung erstellt: %s\n' "$$datei"
        SH
        chmod 0755 /usr/local/bin/wws-backup
        printf '%s\n' \
          '15 3 * * * /usr/local/bin/wws-backup >>/proc/1/fd/1 2>&1' \
          > /etc/crontabs/root
        exec crond -f -l 8 -L /dev/stdout
```

### Sicherung im Unterricht sofort prüfen

Warte, bis im Dienst `backup` die Pakete installiert sind. Öffne in Portainer seine **Console** mit `/bin/sh` und starte denselben Befehl, den Cron später ausführt.

```sh
/usr/local/bin/wws-backup
ls -lh /backup
```

Im Windows-Explorer erscheint eine Datei wie `wws-2026-12-01_03-15-00-ABC123.sql`. Ein Datum und eine Uhrzeit zeigen, wann sie entstanden ist. Bei einem fehlgeschlagenen Dump bleibt keine fertige `.sql`-Datei zurück. Prüfe bei einem Verbindungsfehler das Datenbankpasswort in `login.cnf` und bei einem geplanten Lauf die **Logs** des Containers `backup`. Der erste Paketdownload braucht Internetzugang.

Der Dump enthält Tabellen, Daten, Views, Trigger, gespeicherte Prozeduren und vorhandene Events aus `wws`. Das Konto `wws_kurs` hat dafür Rechte auf der Datenbank `wws`. Datenbankkonten und globale Rechte sind bei MariaDB separat hinterlegt. [Optionen von mariadb-dump](https://mariadb.com/docs/server/clients-and-utilities/backup-restore-and-import-clients/mariadb-dump)

**Für die Erklärung.** Die Datei `login.cnf` enthält die Verbindungsdaten, `mariadb-dump` schreibt die SQL-Datei und Cron übernimmt den Start nach Zeitplan. Die beiden Dollarzeichen im YAML erhalten das Dollarzeichen für die Shell im Container. [Docker-Compose-Interpolation](https://docs.docker.com/reference/compose-file/interpolation/) · [Alpine-Paketindex für den MariaDB-Client](https://pkgs.alpinelinux.org/packages?name=mariadb-client&branch=v3.24&arch=x86_64)

## Benutzer und Rechte üben

Für Übungen mit `CREATE USER`, `GRANT` und `REVOKE` öffne in Portainer beim MariaDB-Container **Console**. Das beim Erststart zufällig erzeugte Root-Passwort steht in den **Logs** des Containers in der Zeile `GENERATED ROOT PASSWORD`. Starte den SQL-Client in der Konsole mit dem folgenden Befehl und gib das Passwort erst bei der Abfrage ein.

```bash
mariadb -u root -p wws
```

## Quellen und Hilfsmittel

- Grundlage sind die WBS-Originalpräsentation von Tag 05 und der WBS-Originaldump.
- KI-Unterstützung bei der Erstellung der Anleitung und des Portainer-Stacks.
