<?php

declare(strict_types=1);

// JSON ist das Standardformat und wird auch für Fehlermeldungen verwendet.
function jsonAntwort(int $status, array $daten): void
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($daten, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
}

// Beide Abfragen liefern ihre Zeilen an dieselbe Formatierung.
function witzeAusgeben(array $witze, string $typ, bool $einzeln): void
{
    if ($typ === 'xml') {
        header('Content-Type: application/xml; charset=utf-8');
        $xml = new XMLWriter();
        $xml->openMemory();
        $xml->setIndent(true);
        $xml->startDocument('1.0', 'UTF-8');

        if (!$einzeln) {
            $xml->startElement('witze');
            $xml->writeAttribute('anzahl', (string) count($witze));
        }

        foreach ($witze as $witz) {
            $xml->startElement('witz');
            $xml->writeElement('id', (string) $witz['id']);
            $xml->writeElement('frage', $witz['frage']);
            $xml->writeElement('pointe', $witz['pointe']);
            $xml->endElement();
        }

        $xml->endDocument();
        echo $xml->outputMemory();
        return;
    }

    if ($typ === 'csv') {
        header('Content-Type: text/csv; charset=utf-8');
        header('Content-Disposition: attachment; filename="witze.csv"');
        $ausgabe = fopen('php://output', 'w');
        fputcsv($ausgabe, ['id', 'frage', 'pointe'], ',', '"', '', "\r\n");

        foreach ($witze as $witz) {
            fputcsv($ausgabe, [$witz['id'], $witz['frage'], $witz['pointe']], ',', '"', '', "\r\n");
        }

        fclose($ausgabe);
        return;
    }

    $daten = $einzeln ? $witze[0] : ['anzahl' => count($witze), 'witze' => $witze];
    jsonAntwort(200, $daten);
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    header('Allow: GET');
    jsonAntwort(405, ['fehler' => 'Diese API nimmt GET-Anfragen an.']);
    return;
}

$typ = $_GET['typ'] ?? '';
if ($typ === '') {
    $typ = 'json';
}
if (!in_array($typ, ['json', 'xml', 'csv'], true)) {
    jsonAntwort(400, ['fehler' => 'Erlaubte Werte für typ sind json, xml und csv.']);
    return;
}

// Ohne Parameter ist die ID null. Bei einer ungültigen Eingabe ist sie false.
$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT, [
    'options' => ['min_range' => 1],
]);
if ($id === false) {
    jsonAntwort(400, ['fehler' => 'Die ID muss eine positive ganze Zahl sein.']);
    return;
}

try {
    // Der Dienstname db und die Zugangsdaten kommen aus dem Portainer-Stack.
    $dsn = sprintf(
        'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
        getenv('DB_HOST'),
        getenv('DB_PORT'),
        getenv('DB_NAME')
    );
    $datenbank = new PDO($dsn, getenv('DB_USER'), getenv('DB_PASSWORD'), [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);

    if ($id === null) {
        $witze = $datenbank->query(
            'SELECT id, frage, pointe FROM witze ORDER BY id'
        )->fetchAll();
        witzeAusgeben($witze, $typ, false);
        return;
    }

    // PDO setzt die ID als eigenen Wert ein. Der SQL-Text bleibt fest.
    $abfrage = $datenbank->prepare(
        'SELECT id, frage, pointe FROM witze WHERE id = :id'
    );
    $abfrage->bindValue(':id', $id, PDO::PARAM_INT);
    $abfrage->execute();
    $witz = $abfrage->fetch();

    if ($witz === false) {
        jsonAntwort(404, ['fehler' => 'Zu dieser ID gibt es keinen Witz.']);
        return;
    }

    witzeAusgeben([$witz], $typ, true);
} catch (PDOException $fehler) {
    error_log('Witze-API: Datenbankfehler ' . $fehler->getCode());
    jsonAntwort(503, ['fehler' => 'Die Datenbank ist gerade nicht verfügbar.']);
}
