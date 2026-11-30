# Zeiterfassung im DB2-Labor

## Anwendung starten

1. Kopiere `html` und `config` nach `\\docker.local\docker\Zeiterfassung`. Für eine vorhandene VM findest du die Einrichtung bei Bedarf in der [SMB-Anleitung](../01-samba-docker-freigabe-nachruesten.md).
2. Füge [stack.yaml](stack.yaml) in Portainer unter **Stacks → Add stack → Web editor** ein und nenne den Stack `zeiterfassung`. Ist er bereits eingerichtet, füge den aktualisierten Inhalt im **Editor** des vorhandenen Stacks ein.
3. Scrolle zu **Environment variables**. Klicke auf **Add environment variable**, sofern die Variable noch fehlt. Gib unter **Name** `ZEIT_DB_PASSWORT` und unter **Value** dein Datenbankpasswort ein. Verwende bei einer bestehenden Datenbank ihr bisheriges Passwort. Klicke auf **Deploy the stack** oder beim bestehenden Stack auf **Update the stack**. [Portainer-Dokumentation](https://docs.portainer.io/user/docker/stacks/add)
4. Öffne `http://docker.local:8100/` und lege unter **Mitarbeiter hinzufügen** einen Mitarbeiter mit Personalnummer, Vorname und Nachname an.
5. Wähle den Mitarbeiter und erfasse zum Test **08:00 bis 10:00 Uhr**, **15 Minuten Pause** und eine Tätigkeit. In der Liste erscheinen der Name, die Tätigkeit und **1 h 45 min** netto. Bei weiteren Buchungen bietet das Tätigkeitsfeld vorhandene Bezeichnungen an.

[.env.example](.env.example) zeigt, wie die Variable als `NAME=WERT` in einer Datei aussehen würde. Für diese Übung genügt die Eingabe direkt in Portainer.

## Datenmodell

| Tabelle | Inhalt und Schlüssel |
|---|---|
| `zeit_mitarbeiter` | Je Mitarbeiter eine Zeile. Die interne `id` ist der Primärschlüssel. Die Personalnummer ist eindeutig. |
| `zeit_taetigkeit` | Je Tätigkeitsbezeichnung eine Zeile mit eigener `id`. Eine Tätigkeit kann in vielen Buchungen vorkommen. |
| `zeit_eintrag` | Je Buchung eine Zeile mit Datum, Beginn, Ende und Pause. `mitarbeiter_id` und `taetigkeit_id` sind Fremdschlüssel. |

Ein Mitarbeiter kann viele Zeiten buchen. Jede Buchung gehört zu genau einem Mitarbeiter und genau einer Tätigkeit. Ändert sich ein Name, steht die Änderung am Stammdatensatz. Die Nettozeit ergibt sich bei der Abfrage aus dem Zeitunterschied abzüglich der Pause. Ein `CHECK` in MariaDB verlangt eine positive Nettozeit im selben Tag.

[index.php](html/index.php) bindet [bootstrap.php](config/bootstrap.php) ein. Diese Datei verbindet sich über PDO mit MariaDB und führt beim ersten Aufruf das `CREATE TABLE` für Stammdaten und Buchungen aus. Beim Speichern verwendet die Anwendung eine Tätigkeit mit genau derselben Bezeichnung wieder. Die Anzeige liest die drei Tabellen per JOIN.

Bei einem Update vom alten Modell werden vorhandene Buchungen einmalig mit ihrer ursprünglichen ID übernommen. Da das alte Modell keine Mitarbeiter kannte, erscheinen diese Buchungen als **Nicht zugeordnet**. Der Altbestand bleibt in `zeiteintrag` erhalten. Die technische Tabelle `zeit_migration` merkt sich, dass die Übernahme abgeschlossen ist.

## Datenmodell und Buchung mit SQL ansehen

Öffne in Portainer die **Console** des MariaDB-Containers **db**. Starte den Client und gib anschließend das Passwort aus `ZEIT_DB_PASSWORT` ein.

```bash
mariadb -u zeiterfassung -p zeiterfassung
```

Bei einem frischen Stack zeigt `SHOW TABLES LIKE 'zeit_%';` vor dem ersten Aufruf der Seite noch keine Tabellen. Öffne die Seite und führe die Abfrage erneut aus.

```sql
SHOW TABLES LIKE 'zeit_%';
SHOW CREATE TABLE zeit_eintrag;
```

`CONCAT()` hängt mehrere Texte in der angegebenen Reihenfolge aneinander. Die Anzeige verbindet damit Vorname, ein Leerzeichen und Nachname. Das Leerzeichen geben wir als eigenen Wert an. `AS mitarbeiter` benennt die Spalte im Abfrageergebnis. Die Namen bleiben in der Tabelle in zwei Spalten gespeichert.

```sql
SELECT CONCAT(vorname, ' ', nachname) AS mitarbeiter
FROM zeit_mitarbeiter;
```

Für Vorname „Alex“ und Nachname „Beispiel“ ergibt das **Alex Beispiel**. In DB2 wird `CONCAT()` in Frage 23 der FPA zu Tag 05 aufgegriffen. Original-FPA Tag 05

Führe [das Buchungsbeispiel](sql/01-ddl-dml-beispiel.sql) Block für Block in derselben Sitzung aus. Es verwendet die drei Fachtabellen mit fiktiven Stammdaten. Nach dem `UPDATE` sinkt die Nettozeit von **105 auf 90 Minuten**. `ROLLBACK` nimmt die Beispieldaten zurück. [MariaDB-Dokumentation zu Transaktionen](https://mariadb.com/docs/server/reference/sql-statements/transactions/start-transaction)

## Quellen und Hilfsmittel

- Zur Orientierung bei Tabellenstrukturen, Constraints und Transaktionen. WBS-Originalfolien Tag 03 · WBS-Originalfolien Tag 04
- KI-Unterstützung bei der Aufteilung des PHP-Codes und der Erstellung des SQL-Beispiels.
