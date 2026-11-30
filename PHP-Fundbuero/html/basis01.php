<!doctype html>
<html lang="de">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Formular abschicken | PHP-Fundbüro</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<main>
    <h1>1. Formular abschicken</h1>
    <p>Schick das Formular ab. Schau danach in die Adresszeile.</p>

    <form method="get" action="basis01.php">
        <label for="gegenstand">Gegenstand</label>
        <input id="gegenstand" name="gegenstand" required maxlength="80">

        <label for="fundort">Fundort</label>
        <input id="fundort" name="fundort" required maxlength="80">

        <button type="submit">Formular abschicken</button>
    </form>

    <p><a href="index.php">Übersicht</a> · <a href="basis02.php">Weiter zu PHP und POST</a></p>
</main>
</body>
</html>
