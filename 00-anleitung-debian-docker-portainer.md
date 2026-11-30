---
lang: de-DE
title: "Unser DB2-Labor mit Docker und Portainer"
subtitle: "Debian in Hyper-V, MariaDB und phpMyAdmin für Tag 02"
module: "Datenbanken und SQL 2"
toc: true
---

# DB2-Labor für Tag 02

Wir setzen eine Debian-VM unter Hyper-V auf. Docker betreibt MariaDB und phpMyAdmin als Container. Portainer verwaltet die Container. Du öffnest **Portainer und phpMyAdmin im Browser auf dem Windows-Host**, also auf dem Rechner mit dem Hyper-V-Manager.

| Was du öffnest | Wofür es da ist | Adresse im Beispiel |
|---|---|---|
| Portainer | Stack einfügen, starten und ansehen | `https://docker.local:9443` |
| phpMyAdmin | Datenbank öffnen, Tabellen ansehen und SQL ausführen | `http://docker.local:8080` |
| MariaDB | Speichert die Tabellen und verarbeitet SQL | `mariadb:3306` innerhalb des Stacks |
| SMB-Freigabe docker | Projektordner und Dateien im Windows-Explorer bearbeiten | `\\docker.local\docker` |

Voraussetzungen sind ein Windows-Host mit verfügbarem Hyper-V, Berechtigung zum Anlegen einer VM und Internetzugang in der VM für Debian-Pakete und Container-Images. Für das Grundlabor brauchst du eine Debian-VM am **Default Switch**. Der Windows-Host dient als Client. Verwende die Webdienste innerhalb dieses lokalen Übungsaufbaus und halte den Default Switch als einzigen VM-Adapter bei.

Wenn Debian, Docker und Portainer schon laufen, kannst du direkt bei [SMB-Freigabe einrichten](#smb-freigabe-einrichten) einsteigen und danach den gewünschten Übungsstack bereitstellen.

## Debian in Hyper-V einrichten

### ISO besorgen

Lade auf dem Windows-Host das **Debian-13-netinst-ISO für amd64** von der [Debian-Downloadseite](https://www.debian.org/distrib/netinst) herunter. Speichere die ISO vollständig lokal. Der kleine Debian-Installer lädt während der Installation weitere Pakete.

### VM anlegen

1. Öffne im Hyper-V-Manager **Neu → Virtueller Computer**. Vergib den Namen **docker**.
2. Wähle **Generation 2**, **4096 MB RAM**, **Default Switch** und eine neue virtuelle Festplatte mit **40 GB**. Stelle unter **Prozessor** zwei virtuelle Prozessoren ein.
3. Binde das Debian-ISO als Startmedium ein. Wähle unter **Sicherheit** für Secure Boot die Vorlage **Microsoft UEFI Certificate Authority**.
4. Öffne vor dem ersten Start bei **docker** die **Einstellungen → Verwaltung → Prüfpunkte**. Entferne den Haken bei **Automatische Prüfpunkte verwenden** und bestätige mit **OK**. Lass die Option **Prüfpunkte aktivieren** eingeschaltet, damit du bei Bedarf einen manuellen Prüfpunkt anlegen kannst.
5. Starte die VM über **Verbinden → Starten**. Drücke bei der Aufforderung zum Start vom ISO rechtzeitig eine Taste.

### Debian installieren

1. Wähle **Graphical install** und stelle Sprache, Standort und Tastatur ein. Lass die Netzwerkkonfiguration am Default Switch automatisch durchführen.
2. Trage als Rechnernamen **docker** ein und lass das Domain-Feld leer. Hyper-V-Name und Debian-Hostname sind getrennt. Wir verwenden denselben Namen für beide.
3. Lass bei einer Neuinstallation das **Root-Passwort leer** und lege das normale Konto **kurs** mit einem eigenen Passwort an. Debian richtet so die Verwaltung über `sudo` für das erste Konto ein.
4. Wähle die geführte Partitionierung auf der neu angelegten **virtuellen Festplatte** und „Alle Dateien auf eine Partition“. Bestätige das Schreiben der Änderungen.
5. Wähle einen Debian-Spiegelserver. Lass das Proxy-Feld leer, sofern kein Proxy vorgegeben ist.
6. Lass bei der Softwareauswahl nur **Standard-Systemwerkzeuge** markiert. Die Desktop-Umgebung und die Serverrollen kannst du abwählen.
7. Starte Debian neu und melde dich mit **kurs** an. Wenn der Installer wieder erscheint, entferne die ISO aus dem virtuellen DVD-Laufwerk.

Auf der **Debian-Konsole** prüfen:

```bash
whoami
hostname
sudo whoami
```

`hostname` soll `docker` ausgeben. `sudo whoami` soll `root` ausgeben. Bei der Passwortabfrage gibst du das Passwort deines normalen Debian-Kontos ein.

**Falls du bereits ein Root-Passwort gesetzt hast und sudo fehlt:** Gib `su -` ein und nutze das Debian-Root-Passwort. Führe als Root den folgenden Block aus. Ersetze `kurs` durch dein tatsächliches normales Konto, falls es anders heißt.

```bash
apt update
apt install -y sudo
usermod -aG sudo kurs
exit
```

Anschließend vollständig abmelden und als normales Konto neu anmelden. Erst weitergehen, wenn `sudo whoami` funktioniert.

### Grundwerkzeuge und Zugriff vom Host

Auf Debian:

```bash
sudo apt update
sudo apt install -y ca-certificates curl avahi-daemon
sudo apt install -y openssh-server
```

Avahi veröffentlicht den Debian-Namen `docker.local` im lokalen Netz. OpenSSH ermöglicht die Anmeldung an der VM von Windows aus.

Öffne auf dem Windows-Host die **Eingabeaufforderung**. Drücke **Windows-Taste + R**, gib `cmd` ein und bestätige mit **Enter**. Verbinde dich mit der VM:

```cmd
ssh kurs@docker.local
```

Melde dich mit deinem Debian-Passwort an. Wenn dein Debian-Benutzer anders heißt, ersetze `kurs` im Befehl. Sobald du angemeldet bist, kannst du die folgenden Debian-Befehle direkt in die SSH-Sitzung im selben Fenster kopieren.

## Docker Engine installieren

Die Schritte verwenden die offizielle Docker-Paketquelle für die neu eingerichtete Debian-VM. Führe die Blöcke auf **Debian** der Reihe nach aus.

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL \
  https://download.docker.com/linux/debian/gpg \
  -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

Kopiere den nächsten Block **komplett bis zur letzten Zeile `EOF`**. Die Zeile `Suites` wird auf Debian automatisch mit dem richtigen Versionsnamen ergänzt.

```bash
sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
```

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io
sudo apt install -y docker-buildx-plugin
sudo apt install -y docker-compose-plugin
```

Führe die Zeilen nacheinander aus. Jede Zeile ist ein eigener Befehl. Gehe erst zur Kontrolle weiter, wenn alle Installationsbefehle erfolgreich waren.

```bash
sudo systemctl enable --now docker
sudo docker run --rm hello-world
sudo docker compose version
```

**Kontrolle:** Du siehst `Hello from Docker!` und anschließend eine Compose-Version.

## Portainer starten

Lege Portainer einmal auf Debian an. Kopiere den gesamten Block. Der Backslash `\` am Zeilenende setzt den Befehl `sudo docker run` in der nächsten Zeile fort.

```bash
sudo docker volume create portainer_data
sudo docker run -d \
  --name portainer \
  --restart=always \
  -p 9443:9443 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  portainer/portainer-ce:lts
sudo docker ps --filter name=portainer
```

Öffne auf dem Windows-Host **`https://docker.local:9443`**. Portainer verwendet bei der Ersteinrichtung ein selbstsigniertes Zertifikat. Prüfe bei einer Zertifikatsmeldung, ob du wirklich die Adresse deiner eigenen VM geöffnet hast, und halte dich an die Vorgaben der Lehrkraft für den Laborzugriff.

1. Lege das Portainer-Administratorkonto mit einem eigenen Passwort an. Falls Portainer einen **Setup token** verlangt, führe diesen Befehl auf Debian aus:

   ```bash
   sudo docker logs --tail 80 portainer
   ```

   Suche in der Ausgabe nach der letzten Zeile mit `setup_token=`. Kopiere den Wert hinter dem Gleichheitszeichen in das Feld **Setup token**.

2. Falls **Set up Edge Compute** erscheint, lass **Enable Edge Compute features** ausgeschaltet und klicke auf **Skip**. Portainer verwaltet Docker direkt auf deiner Debian-VM. Edge Compute ist für entfernte Docker-Umgebungen gedacht.
3. Wähle **Get Started** und öffne die lokale Docker-Umgebung **local**.
4. Unter **Containers** siehst du den Container **portainer**.

Das Volume `portainer_data` bewahrt Portainers Einstellungen auf. Über die lokale Datei `/var/run/docker.sock` kann Portainer Container in dieser VM starten und stoppen.

### Wenn die Ersteinrichtung abläuft

Wenn Portainer beim Anlegen des Administratorkontos **„timed out for security purposes“** meldet, starte die Debian-VM neu. Portainer startet dabei automatisch wieder.

1. Führe in der SSH-Sitzung oder in der Hyper-V-Konsole auf Debian aus:

   ```bash
   sudo reboot
   ```

   Die VM startet neu. Dabei wird deine SSH-Verbindung getrennt.

2. Warte etwa **eine Minute**. Verbinde dich dann in der **Windows-Eingabeaufforderung** erneut per SSH:

   ```cmd
   ssh kurs@docker.local
   ```

   Verwende deinen Debian-Benutzernamen, falls er anders lautet. Wenn du direkt in der Hyper-V-Konsole arbeitest, melde dich dort wieder an.

3. Lade im Browser **`https://docker.local:9443`** neu und wiederhole oben **Schritt 1 zur Ersteinrichtung**. Rufe den Setup-Token bei Bedarf erneut aus den Container-Logs ab. Falls das Administratorkonto bereits angelegt wurde, melde dich mit diesem Konto an.

## MariaDB und phpMyAdmin im Portainer-Webeditor einfügen

1. Öffne in Portainer **Stacks → Add stack → Web editor**. Gib als Stack-Namen **db2-sql** ein.
2. Kopiere den gesamten YAML-Block in den Webeditor. Er steht auch als [Stack-Datei](Dateien/01-mariadb-phpmyadmin.yaml) bereit.
3. Klicke unter **Environment variables** auf **Add environment variable**. Trage als **Name** `DB2_DB_PASSWORT` ein und unter **Value** ein eigenes Datenbankpasswort.
4. Klicke auf **Deploy the stack**. Beim ersten Start lädt Docker beide Images. phpMyAdmin startet, sobald MariaDB seine Initialisierung abgeschlossen hat.

```yaml
services:
  mariadb:
    image: mariadb:11.8
    restart: unless-stopped
    environment:
      MARIADB_RANDOM_ROOT_PASSWORD: "1"
      MARIADB_ROOT_HOST: localhost
      MARIADB_DATABASE: db2
      MARIADB_USER: kurs
      MARIADB_PASSWORD: "${DB2_DB_PASSWORT:?Datenbankpasswort fehlt}"
    volumes:
      - mariadb_data:/var/lib/mysql
    healthcheck:
      test:
        - CMD
        - healthcheck.sh
        - --connect
        - --innodb_initialized
      start_period: 45s
      interval: 10s
      timeout: 5s
      retries: 12

  phpmyadmin:
    image: phpmyadmin:5.2-apache
    restart: unless-stopped
    depends_on:
      mariadb:
        condition: service_healthy
    environment:
      PMA_HOST: mariadb
      PMA_PORT: "3306"
    ports:
      - "8080:80"

volumes:
  mariadb_data:
```

**So hängt das zusammen:** Im Browser landet deine Anfrage auf Port `8080` der Debian-VM. Docker leitet sie an Port `80` von phpMyAdmin weiter. phpMyAdmin verbindet sich intern über den Dienstnamen `mariadb` mit Port `3306`. Der Datenbankport wird auf Debian nicht veröffentlicht. Das Stack-Volume speichert die Datenbank dauerhaft. Weitere Datenbanksysteme kannst du später als eigene Stacks anlegen.

## phpMyAdmin öffnen und SQL prüfen

1. Öffne auf Windows **`http://docker.local:8080/`**. Dieser HTTP-Aufruf ist für das lokale Übungsnetz gedacht.
2. Melde dich mit dem **MariaDB-Konto `kurs`** und dem Passwort, das du unter `DB2_DB_PASSWORT` eingetragen hast an. Das Konto hat Zugriff auf die Datenbank `db2`.
3. Wähle links **db2** und dann oben **SQL**. Führe `SELECT DATABASE(), VERSION();` aus. In der ersten Spalte soll `db2` stehen, in der zweiten eine MariaDB-Version.

MariaDB legt die Datenbank und die Konten beim ersten Start mit leerem Datenvolume an. Wenn du den Stack bereits mit einem anderen Passwort gestartet hast, gilt weiterhin das damals gesetzte Passwort. Das Datenvolume enthält eure Tabellen und muss für die weitere Arbeit erhalten bleiben.

## Mit dem ersten JOIN anfangen

In phpMyAdmin links **db2** wählen. Im Tab **SQL** den folgenden Beispielblock einmal ausführen. Wenn beide Tabellen schon mit den Beispieldaten vorhanden sind, beim Abschnitt mit den Abfragen einsteigen.

```sql
CREATE TABLE kunden (
    kunde_id INT PRIMARY KEY,
    name VARCHAR(80) NOT NULL
);

CREATE TABLE bestellungen (
    bestellung_id INT PRIMARY KEY,
    kunde_id INT NOT NULL,
    artikel VARCHAR(80) NOT NULL,
    FOREIGN KEY (kunde_id)
        REFERENCES kunden (kunde_id)
);

INSERT INTO kunden (kunde_id, name) VALUES
    (1, 'Filiale Nord'),
    (2, 'Filiale Süd'),
    (3, 'Filiale West');

INSERT INTO bestellungen
    (bestellung_id, kunde_id, artikel)
VALUES
    (101, 1, 'Pommes'),
    (102, 1, 'Ketchup'),
    (103, 2, 'Pommes');
```

**Gemeinsam vorhersagen:** Welche Filiale hat noch nichts bestellt? In welcher Abfrage soll sie trotzdem auftauchen?

```sql
SELECT k.name, b.artikel
FROM kunden AS k
INNER JOIN bestellungen AS b
    ON k.kunde_id = b.kunde_id
ORDER BY k.kunde_id, b.bestellung_id;

SELECT k.name, b.artikel
FROM kunden AS k
LEFT JOIN bestellungen AS b
    ON k.kunde_id = b.kunde_id
ORDER BY k.kunde_id, b.bestellung_id;
```

**Erwartung:** Der `INNER JOIN` zeigt drei Bestellungen. Der `LEFT JOIN` zeigt zusätzlich `Filiale West` mit `NULL` bei `artikel`. Beide Abfragen verbinden denselben Primär- und Fremdschlüssel. Der `LEFT JOIN` behält auch Kunden, zu denen keine Bestellung gefunden wurde.

## SMB-Freigabe einrichten

Über die Freigabe **`docker`** bearbeitest du im Windows-Explorer Dateien unter **`/srv/docker`** auf Debian. Richte die Freigabe einmal pro VM ein. Wenn du sie schon nutzt, prüfe den Zugriff im [Windows-Explorer](#projektordner-im-windows-explorer-anlegen).

### Samba installieren und Projektordner anlegen

Führe die Befehle auf **Debian** mit deinem normalen Benutzerkonto aus, zum Beispiel in der SSH-Sitzung aus der Windows-Eingabeaufforderung. Mit `whoami` siehst du deinen Debian-Benutzernamen.

```bash
sudo apt update
sudo apt install -y samba smbclient
LAB_BENUTZER=$(id -un)
if [ ! -d /srv/docker ]; then
  sudo install -d -m 0755 \
    -o "$LAB_BENUTZER" /srv/docker
fi
```

Lege ein Samba-Konto für denselben Benutzernamen an. Setze ein eigenes SMB-Passwort und bestätige es. Wenn für deinen Debian-Benutzer bereits ein Samba-Konto mit bekanntem Passwort existiert, verwende dieses Konto weiter.

```bash
sudo smbpasswd -a "$(id -un)"
```

### Schreibfreigabe mit Vollzugriff einrichten

Sichere die vorhandene Samba-Konfiguration und öffne sie im Editor. Wenn die Sicherung schon existiert, behalte sie bei, indem du die Rückfrage nach dem Überschreiben mit `n` beantwortest.

```bash
sudo cp -i /etc/samba/smb.conf \
  /etc/samba/smb.conf.vor-docker
sudo nano /etc/samba/smb.conf
```

Ergänze im vorhandenen Abschnitt **`[global]`** die folgenden Einstellungen oder korrigiere die schon vorhandenen Zeilen. Schreibe `mandatory` vollständig.

```ini
    server min protocol = SMB2_02
    server signing = mandatory
```

Füge am Ende der Datei den Block **`[docker]`** ein. Wenn er bereits vorhanden ist, bearbeite diesen Block. Ersetze in **beiden Benutzerzeilen** `kurs` durch deinen Debian-Benutzernamen, falls er anders lautet.

```ini
[docker]
    path = /srv/docker
    browseable = yes
    read only = no
    guest ok = no
    valid users = kurs
    admin users = kurs
    inherit owner = yes
    create mask = 0644
    force create mode = 0644
    directory mask = 0755
    force directory mode = 0755
    wide links = no
```

`valid users` lässt dein Konto auf die Freigabe. `admin users` gibt diesem Konto **Vollzugriff auf `/srv/docker` und seine Unterordner**. Du kannst damit auch Projektdateien bearbeiten, die auf Debian einem Container-Benutzer gehören. Neu über SMB angelegte Dateien und Ordner übernehmen den Besitzer des übergeordneten Verzeichnisses. Die Freigabe ist für deine eigene Labor-VM gedacht. Der Datenbankserver verwendet sein Docker-Volume weiter. SQL- und CSV-Exporte kannst du im Projektordner ablegen.

Speichere in nano mit **Strg + O**, **Enter** und **Strg + X**. Prüfe die Konfiguration und starte Samba. Die Befehle nach `&&` laufen nur weiter, wenn der vorherige Schritt erfolgreich war.

```bash
sudo testparm -s &&
  sudo systemctl enable --now smbd &&
  sudo systemctl restart smbd
```

```bash
sudo systemctl status smbd --no-pager
```

In der Ausgabe sollte `active (running)` stehen.

### Projektordner im Windows-Explorer anlegen

1. Öffne auf dem **Windows-Host** den Datei-Explorer. Gib in die Adresszeile `\\docker.local\docker` ein und drücke **Enter**.
2. Wähle bei Bedarf **Anderes Konto verwenden**. Gib als Benutzer zum Beispiel `docker\kurs` und als Passwort dein **SMB-Passwort** an. Verwende bei einem anderen Host- oder Benutzernamen deine eigenen Angaben.
3. Erstelle in der Freigabe den Ordner **webseite** und darin den Unterordner **html**. So entsteht auf Debian **`/srv/docker/webseite/html`**.
4. Lege in `html` eine `smb-test.txt` an. Schreibe eine Zeile hinein und speichere sie.

Prüfe auf Debian, ob der Inhalt aus dem Explorer angekommen ist.

```bash
cat /srv/docker/webseite/html/smb-test.txt
```

Prüfe anschließend im Explorer, ob du die Testdatei umbenennen und löschen kannst.

Für dein nächstes Projekt kannst du dort zum Beispiel eine `index.html` ablegen. Später kann ein Webcontainer den Ordner `/srv/docker/webseite/html` als Projektverzeichnis einbinden. Lege weitere Projekte als eigene Unterordner direkt unter `docker` an.

### Wenn die Freigabe nicht aufgeht

- Wenn Windows den Namen `docker.local` nicht auflöst, nutze im Explorer `\\IP-DER-VM\docker` mit der aktuellen Debian-IPv4-Adresse am Default Switch.
- Wenn die Anmeldung fehlschlägt, prüfe beide Benutzerzeilen in `[docker]` und das SMB-Passwort. Teste die Anmeldung direkt auf Debian mit dem folgenden Befehl.

```bash
smbclient //127.0.0.1/docker \
  -U "$(id -un)" -c 'ls'
```

## Wenn ein Schritt hängt

| Symptom | Das als Nächstes prüfen |
|---|---|
| Die VM bootet das ISO nicht | Ist das ISO eingebunden? Beim Start zügig eine Taste drücken. Bei Secure Boot die Vorlage für Linux prüfen. |
| `docker.local` funktioniert nicht | `hostname` und den Avahi-Dienst prüfen. Falls nötig, `docker.local` durch die aktuelle IPv4-Adresse der Debian-VM am Default Switch ersetzen. |
| `docker` oder `docker.service` fehlt | Zur Docker-Paketinstallation zurück und die erste Fehlermeldung beheben. |
| Portainer lädt nicht | Läuft `portainer` laut `sudo docker ps -a`? Probiere im Windows-Browser die aktuelle IPv4-Adresse der VM mit `https://` und Port `9443`. |
| phpMyAdmin bleibt unerreichbar | Im Stack prüfen, ob MariaDB und phpMyAdmin gestartet sind. Bei MariaDB zunächst die Container-Logs öffnen. Die erste Initialisierung dauert etwas. |
| Port 8080 ist bereits belegt | In der phpMyAdmin-Zeile links z. B. `8081:80` wählen, Stack erneut bereitstellen und im Browser Port `8081` verwenden. |
| `Access denied` bei phpMyAdmin | Benutzer `kurs` und das beim ersten Start gesetzte Datenbankpasswort prüfen. Bei einem bestehenden Datenvolume gilt das ursprünglich gesetzte Passwort. |

## Quellen und Hilfsmittel

- Basis für Hyper-V, Debian, SSH, Avahi, Portainer und die gemeinsame SMB-Freigabe ist die ITSL-Laboranleitung.
- [Debian-Installationshandbuch](https://www.debian.org/releases/trixie/amd64/), [Docker Engine auf Debian](https://docs.docker.com/engine/install/debian/) und [Portainer CE auf Docker](https://docs.portainer.io/start/install-ce/server/docker/linux).
- [Debian-Paket für den SSH-Server](https://packages.debian.org/trixie/openssh-server).
- [Portainer-Webeditor](https://docs.portainer.io/user/docker/stacks/add) und [Zeitüberschreitung bei der Portainer-Ersteinrichtung](https://docs.portainer.io/faqs/installing/your-portainer-instance-has-timed-out-for-security-purposes-error-fix).
- [MariaDB-Image und seine Variablen](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables) und [MariaDB-Healthcheck](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/using-healthcheck-sh).
- [phpMyAdmin-Installation und Docker](https://docs.phpmyadmin.net/en/latest/setup.html#installing-using-docker).
- [Samba-Freigaben und Zugriffsrechte](https://manpages.debian.org/trixie/samba-common-bin/smb.conf.5.en.html) und [Samba-Konto mit smbpasswd](https://manpages.debian.org/trixie/samba-common-bin/smbpasswd.8.en.html).
- Hilfsmittel für diese Unterlage sind KI-gestützte Strukturierung, Anpassung der Einrichtung und Erstellung der JOIN-Übung.
