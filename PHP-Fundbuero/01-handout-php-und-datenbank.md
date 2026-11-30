---
lang: de-DE
title: "Wie PHP mit einer Datenbank arbeitet"
subtitle: "Praxisbeispiel PHP-Fundbüro"
module: "Datenbanken und SQL 2"
toc: false
---

# Einen Fund vom Formular bis zur Datenbank verfolgen

Du schickst denselben blauen Regenschirm durch vier kleine Lernseiten. Erst sendet der Browser das Formular, dann zeigt PHP die Eingabe an. Auf der dritten Seite speicherst du den Fund. Die vierte Seite liest ihn aus MariaDB.

## Das Fundbüro in Portainer starten

**Voraussetzung.** Deine Debian-Docker-VM läuft. Du erreichst Portainer und die SMB-Freigabe `docker`. Nutze nur erfundene Fundmeldungen auf deiner Labor-VM.

1. Öffne [Portainer](https://docker.local:9443/). Wähle **Stacks → Add stack → Web editor**. Nenne den Stack `php-fundbuero` und füge den Inhalt von [stack.yaml](stack.yaml) ein.
2. Klicke unter **Environment variables** auf **Add environment variable**. Trage bei **Name** `FUNDBUERO_DB_PASSWORT` ein. Bei **Value** vergibst du dein eigenes Datenbankpasswort. Klicke auf **Deploy the stack**.
3. Öffne im Windows-Explorer `\\docker.local\docker\PHP-Fundbuero`. Kopiere alle Dateien aus dem Projektordner `html` in den dortigen Ordner `html`. Kopiere [datenbank.php](config/datenbank.php) in den Ordner `config`. Docker legt die beiden Zielordner beim Start an.
4. Öffne das [Fundbüro](http://docker.local:8105/). Die Startseite verlinkt die vier Lernseiten. Falls sie direkt nach dem Start noch nicht lädt, prüfe in Portainer, ob `db` als **healthy** angezeigt wird und `web` läuft. Der Webcontainer richtet beim ersten Start den Datenbanktreiber ein.
5. Öffne [phpMyAdmin](http://docker.local:8106/) in einem zweiten Tab. Melde dich als `fundbuero_app` mit deinem Stack-Passwort an und wähle links die Datenbank `fundbuero`. Die Tabelle `fund` erscheint beim ersten Speichern oder Aufrufen der Fundliste.

Wenn deine VM anders heißt, ersetze `docker.local` in den Adressen und im SMB-Pfad durch ihren Namen oder ihre IP-Adresse.

## Den Datenweg Schritt für Schritt verfolgen

| Seite | Was kommt in diesem Schritt dazu? | Wo siehst du das Ergebnis? |
|---|---|---|
| [basis01.php](html/basis01.php) | Das HTML-Formular schickt die beiden Felder per `GET`. | Die Werte stehen in der Adresszeile. |
| [basis02.php](html/basis02.php) | Das Formular schickt die Werte per `POST`. PHP liest sie aus und zeigt sie an. | Die Seite zeigt die empfangene Eingabe an. |
| [basis03.php](html/basis03.php) | PHP prüft die Eingaben und schreibt sie mit PDO und `INSERT` in MariaDB. | In phpMyAdmin erscheint eine neue Zeile. |
| [basis04.php](html/basis04.php) | PHP liest mit `SELECT` die gespeicherten Zeilen und baut die HTML-Tabelle. | Die Fundliste zeigt dieselbe ID wie phpMyAdmin. |

### Was im PHP-Code zu welchem Schritt gehört

1. **Formular ansehen.** In `basis01.php` steht nur HTML. `method="get"` bestimmt, wie der Browser die Werte sendet. `action="basis01.php"` bestimmt, welche Seite er aufruft.
2. **Formulardaten lesen.** In `basis02.php` wechselt die Methode zu `post`. Das Feld mit `name="gegenstand"` kommt als `$_POST['gegenstand']` bei PHP an. `htmlspecialchars()` stellt Sonderzeichen bei der Ausgabe als Text dar. In dieser Stufe landet der Wert nur in der HTML-Antwort.
3. **Verbindung öffnen und Zeile schreiben.** `basis03.php` prüft die Eingabe und lädt `datenbank.php` mit `require`. Dort öffnet `new PDO(…)` die Verbindung zum Dienst `db`. `prepare()` bereitet das `INSERT` mit seinen Platzhaltern vor. `execute()` übergibt dafür die Werte. MariaDB vergibt die neue `id` automatisch.
4. **Zeilen lesen und HTML erzeugen.** Nach dem Speichern schickt `basis03.php` eine Weiterleitung mit Status `303`. Der Browser ruft `basis04.php` per `GET` auf. Dort startet `query()` das `SELECT`. `fetchAll()` liefert die Zeilen als PHP-Array und `foreach` gibt sie als HTML-Tabelle aus. Bei **F5** wiederholt der Browser nur den Abruf der Liste.

Öffne die vier Dateien nebeneinander im Editor. Vergleiche zuerst das `form`-Element und danach die PHP-Blöcke am Anfang der Seiten.

## Gemeinsam ausprobieren

### Übung 1 Den ersten Fund speichern

1. Starte auf [Lernseite 1](http://docker.local:8105/basis01.php). Gib **Blauer Regenschirm** und **Raum 2** ein. Schick das Formular ab und suche `gegenstand` und `fundort` in der Adresszeile.
2. Öffne [Lernseite 2](http://docker.local:8105/basis02.php). Sende dieselben Werte. Vergleiche die Adresszeile und die Ausgabe auf der Seite.
3. Öffne [Lernseite 3](http://docker.local:8105/basis03.php). Aktiviere im Browser unter **F12 → Netzwerk** die Option **Protokoll beibehalten**. Gib die Werte ein und klicke auf **Fund speichern**. Suche die `POST`-Anfrage für Lernseite 3 und die anschließende `GET`-Anfrage für Lernseite 4. In der **Nutzlast** oder unter **Payload** des `POST` findest du die Formularfelder.
4. Notiere die ID aus der Fundliste auf Lernseite 4. Prüfe in phpMyAdmin unter **SQL**, ob derselbe Eintrag in der Tabelle steht.

```sql
SELECT id, gegenstand, fundort
FROM fund
ORDER BY id DESC;
```

**Kontrolle.** Datenbank und Webseite zeigen zur notierten ID denselben Gegenstand und Fundort. Aktualisiere danach die Webseite mit **F5**. Die ID erscheint weiterhin nur einmal.

### Übung 2 Einen Fundort in MariaDB ändern

1. Ersetze die `0` im folgenden Block durch die ID deines Regenschirms. Führe zuerst nur das `SELECT` aus und prüfe, ob es genau deinen Fund zeigt.
2. Führe danach das `UPDATE` mit derselben `WHERE`-Bedingung aus.

```sql
SELECT id, gegenstand, fundort
FROM fund
WHERE id = 0 AND gegenstand = 'Blauer Regenschirm';

UPDATE fund
SET fundort = 'Empfang'
WHERE id = 0 AND gegenstand = 'Blauer Regenschirm';
```

**Kontrolle.** Lade die Webseite neu. Der Regenschirm steht jetzt am **Empfang**, seine ID bleibt gleich. Beim Neuladen fragt PHP die Datenbank erneut ab.

### Übung 3 Die Reihenfolge im PHP-Code ändern

1. Lege auf Lernseite 3 einen zweiten Fund an. Prüfe auf Lernseite 4, welches Objekt oben steht.
2. Öffne `html/basis04.php` auf der SMB-Freigabe. Suche die `SELECT`-Abfrage und ändere `ORDER BY id DESC` in `ORDER BY id ASC`.
3. Speichere die Datei und lade die Webseite neu. Vergleiche die Reihenfolge mit derselben `SELECT`-Abfrage in phpMyAdmin.

**Kontrolle.** Die kleinere ID steht nun zuerst. Du hast die Abfrage und damit die Darstellung geändert. Die Zeilen in der Datenbank behalten ihre Werte.

## Quellen und Hilfsmittel

- [PHP-Handbuch zu PDO](https://www.php.net/manual/de/book.pdo.php)
- [PHP-Handbuch zu vorbereiteten Abfragen](https://www.php.net/manual/de/pdo.prepare.php)
- [PHP-Handbuch zur Ausgabe von Sonderzeichen in HTML](https://www.php.net/manual/de/function.htmlspecialchars.php)
- KI-Unterstützung bei der Erstellung des Laborbeispiels und des Handouts.
