---
lang: de-DE
title: "SMB-Freigabe für Docker-Projekte nachrüsten"
subtitle: "Projektdateien vom Windows-Explorer aus bearbeiten"
module: "Datenbanken und SQL 2"
toc: false
---

# Die Freigabe docker nachrüsten

Du hast eure Debian-VM bereits eingerichtet und erreichst sie per SSH. Mit diesen Schritten ergänzt du **`\\docker.local\docker`** für deine Projektdateien und SQL- oder CSV-Exporte. Auf Debian liegt der freigegebene Ordner unter **`/srv/docker`**. Dein bestehender MariaDB-Stack kann währenddessen weiterlaufen.

## Einrichtung auf der vorhandenen Debian-VM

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

## Quellen und Hilfsmittel

- Grundlage ist die gemeinsame SMB-Freigabe aus der ITSL-Laboranleitung.
- [Samba-Freigaben und Zugriffsrechte](https://manpages.debian.org/trixie/samba-common-bin/smb.conf.5.en.html) und [Samba-Konto mit smbpasswd](https://manpages.debian.org/trixie/samba-common-bin/smbpasswd.8.en.html).
- KI-Unterstützung bei Strukturierung und Anpassung der Anleitung an das DB2-Labor.
