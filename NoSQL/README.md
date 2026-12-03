---
lang: de-DE
title: "Artikel in MongoDB"
subtitle: "Praxisblatt zu Einsatztag 09"
module: "Datenbanken und SQL 2"
toc: false
---

# Ein Produktkatalog mit unterschiedlichen Merkmalen

Die Warenwirtschaft kennt Artikel, Preise und Artikelnummern. Für den Webshop sollen zusätzlich Produktmerkmale erscheinen. Ein Monitor hat eine Größe in Zoll, ein Kabel eine Länge in Metern. In dieser Übung speicherst du beides als Dokumente in derselben Sammlung. Anschließend suchst du gezielt nach einem Merkmal und prüfst das Ergebnis einer Änderung.

## MongoDB in Portainer starten

Deine bestehende Debian-VM mit Docker und Portainer muss laufen. Öffne Portainer im Browser über die Adresse, die du im Kurs schon benutzt, in der Standardanleitung `https://docker.local:9443/`.

1. Öffne in Portainer deine lokale Docker-Umgebung. Gehe zu **Stacks → Add stack → Web editor**. Gib dem Stack den Namen `db2-mongodb`.
2. Kopiere den folgenden Block in den Editor und wähle **Deploy the stack**. [Stack-Datei öffnen](stack.yaml)

```yaml
services:
  mongodb:
    image: mongo:8.0
    restart: unless-stopped
    command: ["mongod", "--bind_ip", "127.0.0.1"]
    volumes:
      - mongodb_data:/data/db

volumes:
  mongodb_data:
```

Der Stack startet MongoDB in einem eigenen Container. Docker speichert die Daten im Volume `mongodb_data`. Die Verbindung bleibt innerhalb dieses Containers. Du greifst über die Konsole zu, die Portainer im Browser öffnet.

3. Gehe zu **Containers**, wähle den Container des Stacks `db2-mongodb` und öffne **Console → Connect**. Achte beim ersten Start darauf, dass der Status **Running** lautet.
4. Führe diesen Befehl am Linux-Prompt aus.

```bash
mongosh --host 127.0.0.1
```

Jetzt bist du in der MongoDB-Shell. Der folgende Befehl prüft die Verbindung. Bei Erfolg erscheint unter anderem `ok: 1`.

```javascript
db.runCommand({ ping: 1 })
```

Wenn die Verbindung direkt nach dem Start abgelehnt wird, warte kurz und führe den Startbefehl für `mongosh` erneut aus. Wenn der Container beendet ist, öffne in Portainer seine **Logs** und gib die Fehlermeldung im Kurschat weiter.

## Gemeinsam zwei Artikel speichern

Wähle die Übungsdatenbank in der MongoDB-Shell.

```text
use db2_nosql
```

`db` bezeichnet jetzt die ausgewählte Datenbank. Die **Collection** `artikel` ist die Sammlung der Artikeldokumente. Jedes Dokument hat eine eindeutige `_id`. Die verschachtelten Felder unter `merkmale` hängen direkt am jeweiligen Artikel.

Führe diesen Block einmal aus. MongoDB legt die Collection beim ersten erfolgreichen Speichern an.

```javascript
db.artikel.insertMany([
  {
    _id: "A100",
    name: "Monitor",
    preis: 149.90,
    merkmale: { diagonalZoll: 24 }
  },
  {
    _id: "A200",
    name: "Netzwerkkabel",
    preis: 9.90,
    merkmale: { laengeMeter: 5 }
  }
])
```

Die Ausgabe enthält die beiden IDs `A100` und `A200`. Wenn nach erneutem Kopieren eine Meldung mit `duplicate key` erscheint, prüfe zuerst mit der folgenden Abfrage, welche Dokumente schon gespeichert sind.

```javascript
db.artikel.find({}).sort({ _id: 1 })
```

`find({})` liest alle Dokumente. `sort({ _id: 1 })` sortiert die Ausgabe aufsteigend. Schau dir die beiden unterschiedlichen Inhalte von `merkmale` an.

## Ein Merkmal gezielt suchen

> Arbeitsfrage. Welche Artikel haben ein Merkmal `laengeMeter` mit einem Wert von mindestens 3?

```javascript
db.artikel.find({
  "merkmale.laengeMeter": { $gte: 3 }
})
```

Der Punkt führt in das verschachtelte Objekt. `$gte` bedeutet „größer oder gleich“. Im Ausgangsbestand liefert die Abfrage das **Netzwerkkabel A200** mit fünf Metern.

## Einen Preis ändern und danach prüfen

Der erste Teil von `updateOne` wählt das Dokument aus. `$set` setzt den angegebenen Wert. Prüfe anschließend den gespeicherten Artikel mit `findOne`.

```javascript
db.artikel.updateOne(
  { _id: "A200" },
  { $set: { preis: 8.90 } }
)
db.artikel.findOne({ _id: "A200" })
```

Beim ersten Lauf auf dem Ausgangsbestand findest du `matchedCount: 1` und `modifiedCount: 1`. Der Kontrollaufruf zeigt den Preis `8.9`. MongoDB zeigt diese Zahl ohne abschließende Null an. Wenn der Preis schon 8,90 beträgt, bleibt `matchedCount` bei 1 und `modifiedCount` ist 0.

## Selbstlernphase

1. **Einfügen.** Lege ein drittes Dokument an. Verwende die ID `A300`, den Namen `Tastatur`, den Preis `49.90` und unter `merkmale` das Feld `layout` mit dem Wert `DE`. Nutze dafür `db.artikel.insertOne({ ... })` und ersetze die Auslassung durch die tatsächlichen Felder. Prüfe den Eintrag mit `findOne`.
2. **Abfragen.** Zeige alle Artikel mit einem Preis unter 50, deren `merkmale.layout` den Wert `DE` hat. Für „kleiner als“ steht `$lt`. Schreibe beide Bedingungen mit Komma in denselben Filter. Im Übungsbestand soll nur **A300** erscheinen.
3. **Ändern und prüfen.** Setze das Layout von A300 auf `US`. Nutze als Feldpfad in `$set` die Zeichenfolge `"merkmale.layout"`. Prüfe den Artikel mit `findOne` und führe deine Filterabfrage mit `DE` erneut aus. Danach soll sie keinen Treffer liefern.
4. **Begründen.** Erkläre in zwei Sätzen, warum Dokumente für Produktdaten mit wechselnden Merkmalen praktisch sein können und warum Rechnungen und Belege weiterhin gut zur relationalen Warenwirtschaft passen.

**Abgabe.** Reiche deine Befehle und die Ergebnisse vor und nach der Änderung ein. Wenn du heute auf der Trainer-VM zuschaust, notiere deine Befehle und die erwarteten Ergebnisse für den eigenen Durchlauf.

## Wenn beim Einfügen das Feld `0` auftaucht

`insertOne({ … })` speichert ein einzelnes Dokument. Für eine Liste mit mehreren Dokumenten verwendest du `insertMany([{ … }, { … }])`.

Steht nach `insertOne` in der Ausgabe ein Feld `0`, wurden um das Dokument wahrscheinlich zusätzlich eckige Klammern gesetzt. Die Artikel-ID `A300` kann dann unter `0` stehen. Außen hat der Eintrag eine eigene `_id` vom Typ `ObjectId`.

**Falschen Eintrag finden.** Suche nach der Artikel-ID innerhalb des Feldes `0`. In der Ausgabe siehst du die äußere `_id`.

```javascript
db.artikel.find({ "0._id": "A300" })
```

**Genau diesen Eintrag löschen.** Kopiere die Zeichenfolge aus der äußeren `ObjectId` des fehlerhaften Eintrags. Ersetze den Platzhalter in diesem Befehl durch diese Zeichenfolge.

```javascript
db.artikel.deleteOne({ _id: ObjectId("DEINE_OBJECT_ID") })
```

Wenn `deletedCount: 1` erscheint, wurde genau dieses Dokument gelöscht. Prüfe mit der ersten Abfrage, ob der fehlerhafte Eintrag verschwunden ist. Einen bereits korrekt gespeicherten Artikel kannst du mit `db.artikel.findOne({ _id: "A300" })` aufrufen.

## Quellen und Hilfsmittel

- [Offizielles MongoDB-Docker-Image](https://hub.docker.com/_/mongo), [Dokumente einfügen](https://www.mongodb.com/docs/v8.0/tutorial/insert-documents/) und [Dokumente mit mongosh ändern](https://www.mongodb.com/docs/mongodb-shell/crud/update/).
- Fiktive Artikeldaten für die Übung. KI-Unterstützung bei Aufbau, Beispielen und Formulierungen.
