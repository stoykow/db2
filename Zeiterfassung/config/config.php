<?php
declare(strict_types=1);

// Die Zeitzone liefert das passende Datum für neue Buchungen.
// getenv() liest die vom Stack übergebenen Werte. DB_HOST ist der Dienstname db.
return [
    'zeitzone' => 'Europe/Berlin',
    'datenbank' => [
        'dsn' => sprintf(
            'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
            getenv('DB_HOST') ?: 'db',
            getenv('DB_PORT') ?: '3306',
            getenv('DB_NAME') ?: 'zeiterfassung'
        ),
        'benutzer' => getenv('DB_USER') ?: 'zeiterfassung',
        'passwort' => (string) getenv('DB_PASSWORD'),
    ],
];
