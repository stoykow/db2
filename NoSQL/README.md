---
lang: de-DE
title: "Artikel in MongoDB"
subtitle: "Praxisblatt zu Einsatztag 09"
module: "Datenbanken und SQL 2"
toc: false
---

# Ein Produktkatalog mit unterschiedlichen Merkmalen

Die Warenwirtschaft kennt Artikel, Preise und Artikelnummern. Für den Webshop sollen zusätzlich Produktmerkmale erscheinen. Ein Monitor hat eine Größe in Zoll, ein Kabel eine Länge in Metern. In dieser Übung speicherst du beides als Dokumente in derselben Sammlung. Anschließend suchst du gezielt nach einem Merkmal und prüfst das Ergebnis einer Änderung.

## MongoDB und DbGate in Portainer starten

Deine bestehende Debian-VM mit Docker und Portainer muss laufen. Öffne Portainer im Browser über die Adresse, die du im Kurs schon benutzt, in der Standardanleitung `https://docker.local:9443/`.

1. Öffne in Portainer deine lokale Docker-Umgebung. Für einen neuen Stack wähle **Stacks → Add stack → Web editor** und vergib den Namen `db2-mongodb`. Falls der Stack schon läuft, öffne **Stacks → db2-mongodb → Editor**.
2. Öffne die [Stack-Datei](stack.yaml) und kopiere den gesamten Inhalt in den Webeditor.
3. Lege unter **Environment variables** den Namen `DBGATE_PASSWORT` an. Trage bei **Value** ein eigenes Passwort für die DbGate-Anmeldung ein.
4. Wähle **Deploy the stack** oder beim bestehenden Stack **Update the stack**. Das Volume `mongodb_data` wird beim Aktualisieren weiterverwendet. Darin liegen deine gespeicherten Artikel.

MongoDB speichert die Artikel. Der zweite Container, DbGate, zeigt sie im Browser an und verbindet sich intern mit MongoDB. Darum steht die Freigabe für den Webport `8120` im Abschnitt `mongodb` der Stack-Datei.

## Die MongoDB-Shell öffnen

1. Öffne in Portainer **Containers** und wähle den laufenden `mongodb`-Container aus dem Stack `db2-mongodb`.
2. Öffne **Console → Connect** und führe diesen Befehl am Linux-Prompt aus.

```bash
mongosh --host 127.0.0.1
```

Jetzt bist du in der MongoDB-Shell. Der folgende Befehl prüft die Verbindung. Bei Erfolg erscheint unter anderem `ok: 1`.

```javascript
db.runCommand({ ping: 1 })
```

Wenn die Verbindung direkt nach dem Start abgelehnt wird, warte kurz und führe den Startbefehl für `mongosh` erneut aus. Wenn der Container beendet ist, öffne in Portainer seine **Logs** und gib die Fehlermeldung im Kurschat weiter.

Kopiere aus den Beispielen nur den Befehl. In einem Konsolenmitschnitt gehören `db2_nosql>` und `|` zur Anzeige der Shell. Das Zeichen `|` zeigt an, dass die Eingabe noch weitergeht. Mit **Strg+C** brichst du eine unvollständige Eingabe ab.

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

Die Ausgabe enthält die beiden IDs `A100` und `A200`. In `insertedIds: { '0': 'A100', '1': 'A200' }` sind `0` und `1` die Positionen in der eingefügten Liste. Bei `E11000 duplicate key` ist die angegebene `_id` bereits vergeben. Prüfe mit der folgenden Abfrage, welche Dokumente schon gespeichert sind.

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

`find` eignet sich für alle Treffer. `findOne` liefert höchstens ein passendes Dokument und gibt `null` zurück, wenn keins passt. Wenn du einen bestimmten Artikel prüfen möchtest, suche nach seiner eindeutigen `_id`.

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

## Lösungen zur Selbstlernphase

Führe die Befehle der Reihe nach in der MongoDB-Shell in der Datenbank `db2_nosql` aus. Die erwarteten Ergebnisse beziehen sich auf die Beispieldaten aus diesem Praxisblatt.

### Lösung 1. Artikel einfügen

```javascript
db.artikel.insertOne({
  _id: "A300",
  name: "Tastatur",
  preis: 49.90,
  merkmale: { layout: "DE" }
})
db.artikel.findOne({ _id: "A300" })
```

`findOne` zeigt die Tastatur mit dem Preis `49.9` und dem Layout `DE`. Falls `A300` bereits gespeichert ist, führe direkt den Kontrollaufruf aus und prüfe das Layout.

### Lösung 2. Nach Preis und Layout filtern

```javascript
db.artikel.find({
  preis: { $lt: 50 },
  "merkmale.layout": "DE"
}).toArray()
```

Beide Bedingungen müssen erfüllt sein. In der Ergebnisliste steht im Übungsbestand nur `A300`, denn die Tastatur kostet weniger als 50 und hat das Layout `DE`.

### Lösung 3. Layout ändern und prüfen

```javascript
db.artikel.updateOne(
  { _id: "A300" },
  { $set: { "merkmale.layout": "US" } }
)
db.artikel.findOne({ _id: "A300" })
```

`$set` ändert das Feld `layout` innerhalb von `merkmale`. Der Kontrollaufruf zeigt jetzt `merkmale: { layout: "US" }`. Führe die Abfrage aus Lösung 2 erneut aus. Im Übungsbestand erscheint die leere Liste `[]`. Wenn du eine weitere Tastatur wie `A301` mit dem Layout `DE` angelegt hast, kann sie weiterhin erscheinen.

### Lösung 4. Datenmodell begründen

Artikeldokumente können je nach Produkt unterschiedliche Merkmale speichern, etwa die Kabellänge beim Kabel oder das Layout bei der Tastatur. Rechnungen und Belege passen gut zu relationalen Tabellen, weil sich Rechnungen, Kunden und Positionen über Schlüssel eindeutig verknüpfen lassen.

## Zusatzpraxis mit einem Testartikel

Mit der Testtastatur `A400` kannst du Felder ändern, ergänzen und entfernen. Lege sie in `db2_nosql` einmal an. Falls du `A400` schon angelegt hast, prüfe den vorhandenen Eintrag mit `db.artikel.findOne({ _id: "A400" })` und beginne beim Ändern des Layouts.

```javascript
db.artikel.insertOne({
  _id: "A400",
  name: "Testtastatur",
  preis: 49.90,
  merkmale: { layout: "DE" }
})
```

### Das Layout mit `$set` ändern

```javascript
db.artikel.updateOne(
  { _id: "A400" },
  { $set: { "merkmale.layout": "US" } }
)
db.artikel.findOne({ _id: "A400" })
```

Der Feldpfad `"merkmale.layout"` führt zu `layout` innerhalb von `merkmale`. Der Kontrollaufruf zeigt nun das Layout `US`. Andere Merkmale bleiben erhalten.

### Ein einzelnes Feld mit `$unset` entfernen

```javascript
db.artikel.updateOne(
  { _id: "A400" },
  { $unset: { "merkmale.layout": "" } }
)
db.artikel.findOne({ _id: "A400" })
```

`$unset` entfernt das Feld `layout`. Die leere Zeichenfolge `""` ist hier ein Platzhalter. Beim frisch angelegten Testartikel bleibt `merkmale: {}` übrig. Enthält `merkmale` weitere Felder, bleiben sie erhalten.

Wenn `matchedCount: 1` und `modifiedCount: 0` erscheinen, hat MongoDB den Artikel gefunden und keine Änderung vorgenommen. Prüfe, ob das Feld bereits fehlt oder der Pfad falsch geschrieben ist, etwa `merkmal.layout` statt `merkmale.layout`.

### Die ganze Gruppe entfernen und neue Felder anlegen

```javascript
db.artikel.updateOne(
  { _id: "A400" },
  { $unset: { merkmale: "" } }
)
db.artikel.findOne({ _id: "A400" })
```

Jetzt fehlt die gesamte Gruppe `merkmale`. Setze anschließend zwei neue Felder. MongoDB legt die Gruppe dabei automatisch wieder an.

```javascript
db.artikel.updateOne(
  { _id: "A400" },
  {
    $set: {
      "merkmale.farbe": "Schwarz",
      "merkmale.numpad": true
    }
  }
)
db.artikel.findOne({ _id: "A400" })
```

Die Ausgabe enthält `merkmale: { farbe: 'Schwarz', numpad: true }`. Der Wert `true` ist ein Wahrheitswert und wird ohne Anführungszeichen geschrieben.

### Den Testartikel mit `deleteOne` löschen

Prüfe zuerst, welches Dokument du mit dem Filter auswählst.

```javascript
db.artikel.findOne({ _id: "A400" })
```

Wenn das dein Testartikel ist, verwende beim Löschen denselben Filter. Ein leerer Filter `{}` kann einen anderen Artikel treffen.

```javascript
db.artikel.deleteOne({ _id: "A400" })
db.artikel.findOne({ _id: "A400" })
```

`deletedCount: 1` bestätigt das Löschen. Der anschließende Kontrollaufruf gibt `null` zurück. Die anderen Artikel bleiben in der Sammlung.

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

## Artikel im Browser bearbeiten

1. Öffne [http://docker.local:8120/](http://docker.local:8120/) und melde dich mit `kurs` und deinem `DBGATE_PASSWORT` an. Wenn deine Docker-VM anders heißt, verwende ihren Namen und behalte den Port `8120` bei.
2. Öffne die vorbereitete Verbindung **MongoDB Unterricht**. Wähle unter `db2_nosql` die Collection `artikel`. Bei einem frischen Stack lege zuerst die beiden Beispielartikel in der MongoDB-Shell an und lade die Ansicht neu.
3. Öffne das Dokument `A100`. Ändere unter `merkmale` die Bildschirmgröße `diagonalZoll` von `24` auf `27` und speichere die Änderung. Belasse den Wert als Zahl.
4. Prüfe in der MongoDB-Shell, ob die neue Größe gespeichert wurde.

```javascript
db.artikel.findOne({ _id: "A100" })
```

In der Ausgabe soll nun `merkmale: { diagonalZoll: 27 }` stehen. DbGate und die MongoDB-Shell arbeiten mit denselben Dokumenten.

## Quellen und Hilfsmittel

- [Offizielles MongoDB-Docker-Image](https://hub.docker.com/_/mongo), [Dokumente einfügen](https://www.mongodb.com/docs/v8.0/tutorial/insert-documents/) und [Dokumente mit mongosh ändern](https://www.mongodb.com/docs/mongodb-shell/crud/update/).
- [Felder entfernen mit `$unset`](https://www.mongodb.com/docs/v8.0/reference/operator/update/unset/) und [Dokumente gezielt löschen](https://www.mongodb.com/docs/v8.0/reference/method/db.collection.deleteOne/).
- [DbGate-Dokumentation](https://docs.dbgate.io/dbgate/) und [DbGate-Anmeldung und vorkonfigurierte Verbindungen](https://docs.dbgate.io/dbgate/customization/env-variables/).
- Fiktive Artikeldaten für die Übung. KI-Unterstützung bei Aufbau, Beispielen und Formulierungen.
