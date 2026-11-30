<?php
declare(strict_types=1);

// Portainer übergibt diese Einstellungen beim Start an den PHP-Container.
$host = getenv('DB_HOST');
$datenbank = getenv('DB_NAME');
$benutzer = getenv('DB_USER');
$passwort = getenv('DB_PASSWORD');

// PDO öffnet die Verbindung. Der MySQL-Treiber funktioniert auch mit MariaDB.
$pdo = new PDO(
    "mysql:host=$host;dbname=$datenbank;charset=utf8mb4",
    $benutzer,
    $passwort,
    [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]
);

// Beim ersten Aufruf entsteht die Tabelle. Spätere Aufrufe behalten die Daten.
$pdo->exec(<<<'SQL'
    CREATE TABLE IF NOT EXISTS fund (
        id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
        gegenstand VARCHAR(80) NOT NULL,
        fundort VARCHAR(80) NOT NULL
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    SQL
);

return $pdo;
