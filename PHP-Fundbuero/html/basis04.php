<?php
declare(strict_types=1);

$funde = [];
$meldung = '';

try {
    $pdo = require __DIR__ . '/../config/datenbank.php';

    // SELECT liest gespeicherte Zeilen. fetchAll() gibt sie PHP als Array.
    $funde = $pdo->query(
        'SELECT id, gegenstand, fundort FROM fund ORDER BY id DESC'
    )->fetchAll();
} catch (PDOException $fehler) {
    http_response_code(503);
    error_log($fehler->getMessage());
    $meldung = 'Die Fundliste konnte gerade nicht geladen werden.';
}
?>
<!doctype html>
<html lang="de">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Fundliste anzeigen | PHP-Fundbüro</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<main>
    <h1>4. Fundliste aus MariaDB anzeigen</h1>

    <?php if ($meldung !== ''): ?>
        <p role="alert"><?= htmlspecialchars($meldung, ENT_QUOTES, 'UTF-8') ?></p>
    <?php elseif ($funde === []): ?>
        <p>Bisher wurden keine Funde erfasst.</p>
    <?php else: ?>
        <table>
            <thead>
                <tr>
                    <th scope="col">ID</th>
                    <th scope="col">Gegenstand</th>
                    <th scope="col">Fundort</th>
                </tr>
            </thead>
            <tbody>
            <?php foreach ($funde as $fund): ?>
                <tr>
                    <td><?= (int) $fund['id'] ?></td>
                    <td><?= htmlspecialchars($fund['gegenstand'], ENT_QUOTES, 'UTF-8') ?></td>
                    <td><?= htmlspecialchars($fund['fundort'], ENT_QUOTES, 'UTF-8') ?></td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    <?php endif; ?>

    <p><a href="basis03.php">Weiteren Fund erfassen</a> · <a href="index.php">Übersicht</a></p>
</main>
</body>
</html>
