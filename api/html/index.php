<?php

declare(strict_types=1);

// Die API liefert strukturierte Daten, die der Browser als JSON anzeigt.
function antwort(int $status, array $daten): void
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($daten, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    header('Allow: GET');
    antwort(405, ['fehler' => 'Diese API nimmt GET-Anfragen an.']);
    return;
}

// Ohne Parameter ist die ID null. Bei einer ungültigen Eingabe ist sie false.
$id = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT, [
    'options' => ['min_range' => 1],
]);
if ($id === false) {
    antwort(400, ['fehler' => 'Die ID muss eine positive ganze Zahl sein.']);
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
        antwort(200, ['anzahl' => count($witze), 'witze' => $witze]);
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
        antwort(404, ['fehler' => 'Zu dieser ID gibt es keinen Witz.']);
        return;
    }

    antwort(200, $witz);
} catch (PDOException $fehler) {
    error_log('Witze-API: Datenbankfehler ' . $fehler->getCode());
    antwort(503, ['fehler' => 'Die Datenbank ist gerade nicht verfügbar.']);
}
