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

Auf den Originalfolien 17 bis 20 löst ein Zeitplan die Sicherung aus. Im Docker-Labor erstellt der Container `backup` **bei jedem Start einmal eine Sicherung**. Danach löst der Cron-Dienst **jede Stunde zur vollen Stunde** eine weitere Sicherung aus. Der Container erreicht die Datenbank über den internen Dienstnamen `mariadb`. Der fertige SQL-Dump liegt auf Debian unter `/srv/docker/wws/backup` und ist per SMB unter `\\docker.local\docker\wws\backup` erreichbar.

### Backup-Ordner im Windows-Explorer anlegen

1. Öffne im Windows-Explorer `\\docker.local\docker\wws`.
2. Erstelle darin den Ordner **`backup`**, bevor du den Stack in Portainer aktualisierst. Die Freigabe zeigt auf `/srv/docker`. Der neue Ordner liegt damit auf Debian unter `/srv/docker/wws/backup`.

Der Dienst verwendet das vorhandene `WWS_DB_PASSWORT` aus **Environment variables** im Portainer-Stack. Compose übergibt den Wert dem Backup-Container als `MYSQL_PWD`. Das ist das Passwort für das Datenbankkonto `wws_kurs`. [MariaDB-Umgebungsvariablen](https://mariadb.com/docs/server/server-management/install-and-upgrade-mariadb/configuring-mariadb/mariadb-environment-variables)

### Backup-Dienst in Portainer ergänzen

Öffne **Stacks → wws → Editor**. Füge den folgenden Block direkt **vor** der letzten, nicht eingerückten Zeile `volumes:` ein. Die Zeile `backup:` steht mit zwei Leerzeichen auf derselben Ebene wie `mariadb:` und `phpmyadmin:`. Falls es schon einen Dienst `backup` gibt, ersetze seinen Block. Klicke auf **Update the stack**.

```yaml
  backup:
    image: alpine:3.24
    restart: unless-stopped
    depends_on:
      mariadb:
        condition: service_healthy
    environment:
      TZ: Europe/Berlin
      MYSQL_PWD: "${WWS_DB_PASSWORT:?Datenbankpasswort fehlt}"
    volumes:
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
        mariadb-dump --no-defaults --host=mariadb --protocol=tcp \
          --user=wws_kurs \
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
          '0 * * * * /usr/local/bin/wws-backup >>/proc/1/fd/1 2>&1' \
          > /etc/crontabs/root
        if ! /usr/local/bin/wws-backup; then
          echo 'Start-Backup fehlgeschlagen.' >&2
        fi
        exec crond -f -l 8 -L /dev/stdout
```

### Start-Backup prüfen

Nach der Paketinstallation startet der Container das erste Backup. Wenn er zum Beispiel um **10:17 Uhr** bereit ist, sichert er sofort. Danach läuft Cron. Das nächste planmäßige Backup startet um **11:00 Uhr**, sofern die VM und der Container laufen. Bei einem Fehler beim Start-Backup findest du die Meldung in den **Logs** des Containers `backup`. Cron startet trotzdem und versucht die Sicherung zur nächsten vollen Stunde erneut.

Öffne nach dem Containerstart den SMB-Ordner `backup` und prüfe, ob dort eine neue SQL-Datei liegt. Für eine zusätzliche manuelle Sicherung öffne in Portainer die **Console** des Containers `backup` mit `/bin/sh` und führe aus.

```sh
/usr/local/bin/wws-backup
ls -lh /backup
```

Im Windows-Explorer erscheint eine Datei wie `wws-2026-12-01_10-00-00-ABC123.sql`. Ein Datum und eine Uhrzeit zeigen, wann sie entstanden ist. Bei einem fehlgeschlagenen Dump bleibt keine fertige `.sql`-Datei zurück. Prüfe bei einem Verbindungsfehler den Wert von `WWS_DB_PASSWORT` in Portainer und bei einem geplanten Lauf die **Logs** des Containers `backup`. Der erste Paketdownload braucht Internetzugang.

Der Dump enthält Tabellen, Daten, Views, Trigger, gespeicherte Prozeduren und vorhandene Events aus `wws`. Das Konto `wws_kurs` hat dafür Rechte auf der Datenbank `wws`. Datenbankkonten und globale Rechte sind bei MariaDB separat hinterlegt. [Optionen von mariadb-dump](https://mariadb.com/docs/server/clients-and-utilities/backup-restore-and-import-clients/mariadb-dump)

**Für die Erklärung.** Der Zeitplan läuft im Container. `0 * * * *` bedeutet Minute 0 jeder Stunde. `mariadb-dump` schreibt die SQL-Datei. Die beiden Dollarzeichen im YAML erhalten das Dollarzeichen für die Shell im Container. [Docker-Compose-Interpolation](https://docs.docker.com/reference/compose-file/interpolation/) · [Alpine-Paketindex für den MariaDB-Client](https://pkgs.alpinelinux.org/packages?name=mariadb-client&branch=v3.24&arch=x86_64)

## Benutzer und Rechte üben

Für Übungen mit `CREATE USER`, `GRANT` und `REVOKE` öffne in Portainer beim MariaDB-Container **Console**. Das beim Erststart zufällig erzeugte Root-Passwort steht in den **Logs** des Containers in der Zeile `GENERATED ROOT PASSWORD`. Starte den SQL-Client in der Konsole mit dem folgenden Befehl und gib das Passwort erst bei der Abfrage ein.

```bash
mariadb -u root -p wws
```

## Quellen und Hilfsmittel

- Grundlage sind die WBS-Originalpräsentation von Tag 05 und der WBS-Originaldump.
- KI-Unterstützung bei der Erstellung der Anleitung und des Portainer-Stacks.
