<?php
declare(strict_types=1);

function starteDatenbank(array $datenbank): PDO
{
    // PDO ist die PHP-Verbindung zu MariaDB. FETCH_ASSOC liefert Spaltennamen als Schlüssel.
    $db = new PDO(
        $datenbank['dsn'],
        $datenbank['benutzer'],
        $datenbank['passwort'],
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );

    // Eine Migration führt eine bestehende Datenbank auf einen neuen Tabellenstand.
    // zeit_migration merkt sich die Version. Ist Version 2 eingetragen, ist alles eingerichtet.
    $db->exec(<<<'SQL'
        CREATE TABLE IF NOT EXISTS zeit_migration (
            version INT UNSIGNED PRIMARY KEY,
            ausgefuehrt_am TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB
        SQL
    );
    if ($db->query('SELECT version FROM zeit_migration WHERE version = 2')->fetchColumn()) {
        return $db;
    }

    // Mitarbeiter zuerst anlegen. Die Buchung braucht später die interne id.
    // UNIQUE hält die Personalnummer eindeutig, unabhängig vom Primärschlüssel id.
    $db->exec(<<<'SQL'
        CREATE TABLE IF NOT EXISTS zeit_mitarbeiter (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            personalnummer VARCHAR(24) NOT NULL UNIQUE,
            vorname VARCHAR(80) NOT NULL,
            nachname VARCHAR(80) NOT NULL
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        SQL
    );
    // Eine Tätigkeitsbezeichnung wird einmal gespeichert und kann in vielen Buchungen stehen.
    $db->exec(<<<'SQL'
        CREATE TABLE IF NOT EXISTS zeit_taetigkeit (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            bezeichnung VARCHAR(160) COLLATE utf8mb4_bin NOT NULL UNIQUE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        SQL
    );
    // FOREIGN KEY verlangt, dass beide IDs bereits existieren.
    // ON DELETE RESTRICT schützt Stammdaten, solange Buchungen darauf verweisen.
    // CHECK verlangt, dass am selben Tag nach Abzug der Pause Arbeitszeit übrig bleibt.
    $db->exec(<<<'SQL'
        CREATE TABLE IF NOT EXISTS zeit_eintrag (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            mitarbeiter_id INT UNSIGNED NOT NULL,
            taetigkeit_id INT UNSIGNED NOT NULL,
            datum DATE NOT NULL,
            beginn TIME NOT NULL,
            ende TIME NOT NULL,
            pause_minuten SMALLINT UNSIGNED NOT NULL,
            INDEX ix_zeit_eintrag_datum (datum, beginn),
            CONSTRAINT fk_zeit_eintrag_mitarbeiter
                FOREIGN KEY (mitarbeiter_id) REFERENCES zeit_mitarbeiter (id)
                ON DELETE RESTRICT,
            CONSTRAINT fk_zeit_eintrag_taetigkeit
                FOREIGN KEY (taetigkeit_id) REFERENCES zeit_taetigkeit (id)
                ON DELETE RESTRICT,
            CONSTRAINT chk_zeit_eintrag_arbeitszeit
                CHECK (
                    beginn >= '00:00:00'
                    AND ende < '24:00:00'
                    AND TIME_TO_SEC(TIMEDIFF(ende, beginn)) DIV 60 > pause_minuten
                )
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        SQL
    );

    uebernehmeAltbestand($db);

    return $db;
}

function uebernehmeAltbestand(PDO $db): void
{
    // Der Versionseintrag stellt sicher, dass auch bei gleichzeitigen Aufrufen
    // nur eine Sitzung die alten Buchungen übernimmt.
    $db->beginTransaction();
    try {
        $neu = $db->exec(<<<'SQL'
            INSERT INTO zeit_migration (version) VALUES (2)
            ON DUPLICATE KEY UPDATE version = version
            SQL
        );
        // information_schema enthält Informationen über vorhandene Tabellen.
        $altTabelle = $db->query(<<<'SQL'
            SELECT 1
            FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zeiteintrag'
            SQL
        )->fetchColumn();

        // Bei einem frischen Stack entfällt dieser Block. Alte Buchungen erhalten
        // einen gemeinsamen Mitarbeitereintrag, weil die alte Tabelle keine Zuordnung hatte.
        if ($neu === 1 && $altTabelle && $db->query('SELECT 1 FROM zeiteintrag LIMIT 1')->fetchColumn()) {
            $db->exec(<<<'SQL'
                INSERT INTO zeit_mitarbeiter (personalnummer, vorname, nachname)
                VALUES ('IMPORT-ALT', 'Nicht', 'zugeordnet')
                SQL
            );
            // INSERT ... SELECT kopiert Ergebnisse einer Abfrage in eine andere Tabelle.
            // DISTINCT fasst gleiche Tätigkeitsbezeichnungen zusammen.
            $db->exec(<<<'SQL'
                INSERT INTO zeit_taetigkeit (bezeichnung)
                SELECT DISTINCT CONVERT(taetigkeit USING utf8mb4) COLLATE utf8mb4_bin
                FROM zeiteintrag
                ON DUPLICATE KEY UPDATE bezeichnung = zeit_taetigkeit.bezeichnung
                SQL
            );
            $db->exec(<<<'SQL'
                INSERT INTO zeit_eintrag
                    (id, mitarbeiter_id, taetigkeit_id, datum, beginn, ende, pause_minuten)
                SELECT alt.id, m.id, t.id, alt.datum, alt.beginn, alt.ende, alt.pause_minuten
                FROM zeiteintrag AS alt
                JOIN zeit_mitarbeiter AS m ON m.personalnummer = 'IMPORT-ALT'
                JOIN zeit_taetigkeit AS t
                    ON t.bezeichnung = CONVERT(alt.taetigkeit USING utf8mb4) COLLATE utf8mb4_bin
                SQL
            );
        }
        // Version und übernommene Buchungen werden gemeinsam bestätigt.
        $db->commit();
    } catch (PDOException $exception) {
        if ($db->inTransaction()) {
            $db->rollBack();
        }
        throw $exception;
    }
}
