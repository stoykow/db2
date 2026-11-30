<?php
declare(strict_types=1);

// Nur nach dem Absenden stehen Formularwerte in $_POST.
$abgeschickt = $_SERVER['REQUEST_METHOD'] === 'POST';
$gegenstand = $_POST['gegenstand'] ?? '';
$fundort = $_POST['fundort'] ?? '';

// PHP gibt die Werte unten als Text in HTML aus.
$gegenstand = is_string($gegenstand) ? $gegenstand : '';
$fundort = is_string($fundort) ? $fundort : '';
?>
<!doctype html>
<html lang="de">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Eingabe mit PHP anzeigen | PHP-Fundbüro</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<main>
    <h1>2. Eingabe mit PHP anzeigen</h1>

    <form method="post" action="basis02.php">
        <label for="gegenstand">Gegenstand</label>
        <input id="gegenstand" name="gegenstand" required maxlength="80">

        <label for="fundort">Fundort</label>
        <input id="fundort" name="fundort" required maxlength="80">

        <button type="submit">Eingabe anzeigen</button>
    </form>

    <?php if ($abgeschickt): ?>
        <section aria-labelledby="eingabe">
            <h2 id="eingabe">Bei PHP angekommen</h2>
            <p>Gegenstand: <?= htmlspecialchars($gegenstand, ENT_QUOTES, 'UTF-8') ?></p>
            <p>Fundort: <?= htmlspecialchars($fundort, ENT_QUOTES, 'UTF-8') ?></p>
        </section>
    <?php endif; ?>

    <p><a href="index.php">Übersicht</a> · <a href="basis03.php">Weiter zum Speichern</a></p>
</main>
</body>
</html>
