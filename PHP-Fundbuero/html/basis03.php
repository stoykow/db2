<?php
declare(strict_types=1);

// Die Felder müssen aus je 1 bis 80 Zeichen in einer Zeile bestehen.
function gueltigerText(string $wert): bool
{
    return preg_match('/\A[^\p{Cc}]{1,80}\z/u', $wert) === 1;
}

$meldung = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $gegenstand = $_POST['gegenstand'] ?? '';
    $fundort = $_POST['fundort'] ?? '';
    $gegenstand = is_string($gegenstand) ? trim($gegenstand) : '';
    $fundort = is_string($fundort) ? trim($fundort) : '';

    if (gueltigerText($gegenstand) && gueltigerText($fundort)) {
        try {
            // Die Konfigurationsdatei gibt die PDO-Verbindung zurück.
            $pdo = require __DIR__ . '/../config/datenbank.php';

            // prepare() erhält den SQL-Befehl. execute() erhält die Werte.
            $speichern = $pdo->prepare(
                'INSERT INTO fund (gegenstand, fundort)
                 VALUES (:gegenstand, :fundort)'
            );
            $speichern->execute([
                'gegenstand' => $gegenstand,
                'fundort' => $fundort,
            ]);

            // Der Browser lädt die Fundliste als neuen GET.
            header('Location: basis04.php', true, 303);
            exit;
        } catch (PDOException $fehler) {
            http_response_code(503);
            error_log($fehler->getMessage());
            $meldung = 'Der Fund konnte gerade nicht gespeichert werden.';
        }
    } else {
        http_response_code(422);
        $meldung = 'Gib in beide Felder jeweils 1 bis 80 Zeichen ein.';
    }
}
?>
<!doctype html>
<html lang="de">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Fund speichern | PHP-Fundbüro</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<main>
    <h1>3. Fund in MariaDB speichern</h1>
    <p>Speichere einen Fund. Danach öffnet sich die Fundliste.</p>

    <?php if ($meldung !== ''): ?>
        <p role="alert"><?= htmlspecialchars($meldung, ENT_QUOTES, 'UTF-8') ?></p>
    <?php endif; ?>

    <form method="post" action="basis03.php">
        <label for="gegenstand">Gegenstand</label>
        <input id="gegenstand" name="gegenstand" required maxlength="80">

        <label for="fundort">Fundort</label>
        <input id="fundort" name="fundort" required maxlength="80">

        <button type="submit">Fund speichern</button>
    </form>

    <p><a href="index.php">Übersicht</a> · <a href="basis04.php">Zur Fundliste</a></p>
</main>
</body>
</html>
