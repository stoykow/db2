<?php
declare(strict_types=1);

$config = require dirname(__DIR__) . '/config/config.php';
require_once dirname(__DIR__) . '/config/bootstrap.php';
date_default_timezone_set($config['zeitzone']);
session_start(['cookie_httponly' => true, 'cookie_samesite' => 'Lax']);

// Backend: Eingaben prüfen, Nettozeit berechnen und in MariaDB speichern.
// html() sorgt dafür, dass eingegebene Zeichen im Browser als Text erscheinen.
function html(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

// Aus 08:30 werden 510 Minuten seit Mitternacht. So lassen sich Zeiten subtrahieren.
function zeitInMinuten(string $wert): ?int
{
    if (!preg_match('/\A(?:[01]\d|2[0-3]):[0-5]\d\z/', $wert)) {
        return null;
    }

    [$stunden, $minuten] = explode(':', $wert);
    return (int) $stunden * 60 + (int) $minuten;
}

function dauerAnzeigen(int $minuten): string
{
    return sprintf('%d h %02d min', intdiv($minuten, 60), $minuten % 60);
}

function formDaten(array $werte): array
{
    foreach (array_keys($werte) as $feld) {
        $eingabe = $_POST[$feld] ?? '';
        $werte[$feld] = is_string($eingabe) ? trim($eingabe, " \t\r\n") : '';
    }
    return $werte;
}

// Die Meldung überlebt die Weiterleitung. Aktualisieren sendet das Formular nicht erneut.
function speicherBestaetigen(string $meldung): never
{
    $_SESSION['meldung'] = $meldung;
    header('Location: ./', true, 303);
    exit;
}

// Der Zufallswert im Formular verknüpft den Sendevorgang mit dieser Sitzung.
$_SESSION['csrf'] ??= bin2hex(random_bytes(32));
$meldung = $_SESSION['meldung'] ?? '';
unset($_SESSION['meldung']);

$werte = [
    'mitarbeiter_id' => '',
    'datum' => date('Y-m-d'),
    'beginn' => '',
    'ende' => '',
    'pause' => '0',
    'taetigkeit' => '',
];
$person = ['personalnummer' => '', 'vorname' => '', 'nachname' => ''];
$fehler = [];
$mitarbeiter = [];
$taetigkeiten = [];
$eintraege = [];
$gesamtminuten = 0;
$bereit = false;
$pause = null;
$mitarbeiterId = false;
$istPost = ($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST';
$personAnlegen = $istPost && ($_POST['aktion'] ?? '') === 'mitarbeiter';

// Beide Formulare senden per POST. Das Feld aktion sagt PHP, welches gesendet wurde.
if ($istPost) {
    $token = $_POST['csrf'] ?? '';
    if ($personAnlegen) {
        $person = formDaten($person);
    } else {
        $werte = formDaten($werte);
    }

    if (!is_string($token) || !hash_equals($_SESSION['csrf'], $token)) {
        http_response_code(400);
        $fehler[] = 'Deine Sitzung ist abgelaufen. Lade die Seite neu.';
    } else {
        if ($personAnlegen) {
            if (!preg_match('/\A[A-Za-z0-9][A-Za-z0-9_-]{0,23}\z/', $person['personalnummer'])
                || strcasecmp($person['personalnummer'], 'IMPORT-ALT') === 0) {
                $fehler[] = 'Gib eine eigene Personalnummer mit bis zu 24 Zeichen ein.';
            }
            foreach (['vorname', 'nachname'] as $feld) {
                if (preg_match('/\A[^\x00-\x1f\x7f]{1,80}\z/u', $person[$feld]) !== 1) {
                    $fehler[] = 'Gib Vor- und Nachname mit jeweils höchstens 80 Zeichen ein.';
                    break;
                }
            }
        } else {
            $mitarbeiterId = filter_var(
                $werte['mitarbeiter_id'],
                FILTER_VALIDATE_INT,
                ['options' => ['min_range' => 1]]
            );
            if ($mitarbeiterId === false) {
                $fehler[] = 'Wähle einen Mitarbeiter aus.';
            }

            $datum = null;
            if (preg_match('/\A[1-9]\d{3}-\d{2}-\d{2}\z/', $werte['datum'])) {
                $datum = DateTimeImmutable::createFromFormat('!Y-m-d', $werte['datum']);
            }
            if (!$datum || $datum->format('Y-m-d') !== $werte['datum']) {
                $fehler[] = 'Gib ein gültiges Datum ein.';
            }

            $beginn = zeitInMinuten($werte['beginn']);
            $ende = zeitInMinuten($werte['ende']);
            $pause = filter_var(
                $werte['pause'],
                FILTER_VALIDATE_INT,
                ['options' => ['min_range' => 0, 'max_range' => 1439]]
            );
            if ($pause === false) {
                $fehler[] = 'Gib die Pause als ganze Zahl ab 0 Minuten ein.';
            }
            if ($beginn === null || $ende === null || $ende <= $beginn) {
                $fehler[] = 'Das Ende muss am selben Tag nach dem Beginn liegen.';
            } elseif ($pause !== false && $ende - $beginn <= $pause) {
                $fehler[] = 'Die Pause muss kürzer als die Zeit zwischen Beginn und Ende sein.';
            }

            if (preg_match('/\A[^\x00-\x1f\x7f]{1,160}\z/u', $werte['taetigkeit']) !== 1) {
                $fehler[] = 'Beschreibe die Tätigkeit mit 1 bis 160 Zeichen.';
            }
        }
        if ($fehler) {
            http_response_code(422);
        }
    }
}

try {
    $db = starteDatenbank($config['datenbank']);

    if ($personAnlegen && !$fehler) {
        // Fragezeichen sind Platzhalter. execute() übergibt die Formularwerte der Reihe nach.
        // Bei doppelter Personalnummer wird der vorhandene Datensatz beibehalten.
        $neuePerson = $db->prepare(<<<'SQL'
            INSERT INTO zeit_mitarbeiter (personalnummer, vorname, nachname)
            VALUES (?, ?, ?)
            ON DUPLICATE KEY UPDATE personalnummer = personalnummer
            SQL
        );
        $neuePerson->execute([$person['personalnummer'], $person['vorname'], $person['nachname']]);
        if ($neuePerson->rowCount() === 0) {
            http_response_code(422);
            $fehler[] = 'Diese Personalnummer ist bereits vergeben.';
        } else {
            speicherBestaetigen('Mitarbeiter angelegt.');
        }
    }

    // Die Mitarbeiterliste liefert Namen und die ID für das Auswahlfeld im Formular.
    $mitarbeiter = $db->query(<<<'SQL'
        SELECT id, personalnummer, vorname, nachname
        FROM zeit_mitarbeiter
        WHERE personalnummer <> 'IMPORT-ALT'
        ORDER BY nachname, vorname, personalnummer
        SQL
    )->fetchAll();

    if ($istPost && !$personAnlegen && !$fehler) {
        if (!in_array($mitarbeiterId, array_map('intval', array_column($mitarbeiter, 'id')), true)) {
            http_response_code(422);
            $fehler[] = 'Dieser Mitarbeiter steht nicht zur Auswahl.';
        } else {
            // Tätigkeit und Buchung werden zusammen gespeichert. COMMIT bestätigt beide Schritte.
            $db->beginTransaction();

            // Ist die Tätigkeit vorhanden, liefert LAST_INSERT_ID(id) ihre vorhandene ID.
            $taetigkeit = $db->prepare(<<<'SQL'
                INSERT INTO zeit_taetigkeit (bezeichnung) VALUES (?)
                ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)
                SQL
            );
            $taetigkeit->execute([$werte['taetigkeit']]);
            $taetigkeitId = $db->lastInsertId();

            $eintrag = $db->prepare(<<<'SQL'
                INSERT INTO zeit_eintrag
                    (mitarbeiter_id, taetigkeit_id, datum, beginn, ende, pause_minuten)
                VALUES (?, ?, ?, ?, ?, ?)
                SQL
            );
            $eintrag->execute([
                $mitarbeiterId,
                $taetigkeitId,
                $werte['datum'],
                $werte['beginn'] . ':00',
                $werte['ende'] . ':00',
                $pause,
            ]);
            $db->commit();
            speicherBestaetigen('Eintrag gespeichert.');
        }
    }

    // Die Tätigkeitsliste liefert Vorschläge. Der JOIN darunter füllt die Ergebnistabelle.
    $taetigkeiten = $db->query('SELECT bezeichnung FROM zeit_taetigkeit ORDER BY bezeichnung')
        ->fetchAll(PDO::FETCH_COLUMN);
    // Die Nettozeit steht als berechnete Spalte im Ergebnis. Sie wird aus Ende,
    // Beginn und Pause berechnet, wenn MariaDB die Buchung liest.
    $eintraege = $db->query(<<<'SQL'
        SELECT z.datum, z.beginn, z.ende, z.pause_minuten,
               TIME_TO_SEC(TIMEDIFF(z.ende, z.beginn)) DIV 60
                   - CAST(z.pause_minuten AS SIGNED) AS netto_minuten,
               CONCAT(m.vorname, ' ', m.nachname) AS mitarbeiter,
               t.bezeichnung AS taetigkeit
        FROM zeit_eintrag AS z
        JOIN zeit_mitarbeiter AS m ON m.id = z.mitarbeiter_id
        JOIN zeit_taetigkeit AS t ON t.id = z.taetigkeit_id
        ORDER BY z.datum DESC, z.beginn DESC, z.id DESC
        SQL
    )->fetchAll();
    $gesamtminuten = (int) array_sum(array_column($eintraege, 'netto_minuten'));
    $bereit = true;
} catch (PDOException $exception) {
    if (isset($db) && $db->inTransaction()) {
        $db->rollBack();
    }
    error_log('Zeiterfassung: Datenbankfehler ' . $exception->getCode());
    http_response_code(503);
    $fehler[] = 'Die Datenbank ist gerade nicht erreichbar. Prüfe den Stack in Portainer.';
}
?>
<!doctype html>
<html lang="de">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Zeiterfassung</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<!-- Frontend: Formular und Tabelle, die der Browser anzeigt. -->
<main>
    <header class="kopf">
        <h1>Zeiterfassung</h1>
        <?php if ($bereit): ?>
            <p class="summe"><span class="hinweis">Gesamtzeit</span>
                <strong><?= html(dauerAnzeigen($gesamtminuten)) ?></strong>
            </p>
        <?php endif; ?>
    </header>

    <?php if ($meldung !== ''): ?>
        <p class="meldung" role="status"><?= html($meldung) ?></p>
    <?php endif; ?>

    <?php if ($fehler): ?>
        <div class="meldung fehler" role="alert">
            <ul>
                <?php foreach ($fehler as $fehlertext): ?>
                    <li><?= html($fehlertext) ?></li>
                <?php endforeach; ?>
            </ul>
        </div>
    <?php endif; ?>

    <div class="arbeitsbereich">
        <section class="karte" aria-labelledby="erfassen">
            <h2 id="erfassen">Arbeitszeit erfassen</h2>
            <?php if ($bereit): ?>
                <details class="stammdaten"<?= !$mitarbeiter || $personAnlegen ? ' open' : '' ?>>
                    <summary>Mitarbeiter hinzufügen</summary>
                    <form method="post">
                        <input type="hidden" name="aktion" value="mitarbeiter">
                        <input type="hidden" name="csrf" value="<?= html($_SESSION['csrf']) ?>">
                        <div class="felder">
                            <label class="breit">Personalnummer
                                <input name="personalnummer" maxlength="24" required value="<?= html($person['personalnummer']) ?>">
                            </label>
                            <label>Vorname
                                <input name="vorname" maxlength="80" required value="<?= html($person['vorname']) ?>">
                            </label>
                            <label>Nachname
                                <input name="nachname" maxlength="80" required value="<?= html($person['nachname']) ?>">
                            </label>
                        </div>
                        <button type="submit">Mitarbeiter speichern</button>
                    </form>
                </details>
            <?php endif; ?>
            <form method="post">
                <input type="hidden" name="aktion" value="zeit">
                <input type="hidden" name="csrf" value="<?= html($_SESSION['csrf']) ?>">
                <div class="felder">
                    <label class="breit">Mitarbeiter
                        <select name="mitarbeiter_id" required>
                            <option value="">Bitte auswählen</option>
                            <?php foreach ($mitarbeiter as $auswahl): ?>
                                <option value="<?= (int) $auswahl['id'] ?>"<?= (int) $auswahl['id'] === $mitarbeiterId ? ' selected' : '' ?>>
                                    <?= html($auswahl['vorname'] . ' ' . $auswahl['nachname'] . ' (' . $auswahl['personalnummer'] . ')') ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </label>
                    <label class="breit">Datum
                        <input type="date" name="datum" required value="<?= html($werte['datum']) ?>">
                    </label>
                    <label>Beginn
                        <input type="time" name="beginn" required value="<?= html($werte['beginn']) ?>">
                    </label>
                    <label>Ende
                        <input type="time" name="ende" required value="<?= html($werte['ende']) ?>">
                    </label>
                    <label class="breit">Pause (Minuten)
                        <input type="number" name="pause" min="0" max="1439" step="1" required value="<?= html($werte['pause']) ?>">
                    </label>
                    <label class="breit">Tätigkeit
                        <input type="text" name="taetigkeit" list="taetigkeiten" maxlength="160" required value="<?= html($werte['taetigkeit']) ?>">
                        <datalist id="taetigkeiten">
                            <?php foreach ($taetigkeiten as $bezeichnung): ?>
                                <option value="<?= html($bezeichnung) ?>"></option>
                            <?php endforeach; ?>
                        </datalist>
                    </label>
                </div>
                <div class="aktionen">
                    <p class="hinweis"><?= $bereit && !$mitarbeiter ? 'Lege zuerst einen Mitarbeiter an.' : 'Beginn und Ende liegen am selben Tag.' ?></p>
                    <button type="submit"<?= $bereit && $mitarbeiter ? '' : ' disabled' ?>>Speichern</button>
                </div>
            </form>
        </section>

        <section class="karte" aria-labelledby="eintraege">
            <h2 id="eintraege">Einträge</h2>
            <div class="liste">
                <?php if (!$bereit): ?>
                    <p class="hinweis">Die Einträge können gerade nicht geladen werden.</p>
                <?php elseif (!$eintraege): ?>
                    <p class="hinweis">Noch keine Arbeitszeiten erfasst.</p>
                <?php else: ?>
                    <div class="tabellenbereich" role="region"
                         aria-label="Erfasste Arbeitszeiten" tabindex="0">
                        <table aria-labelledby="eintraege">
                            <thead>
                                <tr>
                                    <th scope="col">Datum</th>
                                    <th scope="col">Mitarbeiter</th>
                                    <th scope="col">Tätigkeit</th>
                                    <th scope="col">Beginn</th>
                                    <th scope="col">Ende</th>
                                    <th scope="col">Pause</th>
                                    <th scope="col">Netto</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($eintraege as $eintrag): ?>
                                    <tr>
                                        <td class="zeit"><?= html((new DateTimeImmutable($eintrag['datum']))->format('d.m.Y')) ?></td>
                                        <td><?= html($eintrag['mitarbeiter']) ?></td>
                                        <td class="taetigkeit"><?= html($eintrag['taetigkeit']) ?></td>
                                        <td class="zeit"><?= html(substr($eintrag['beginn'], 0, 5)) ?></td>
                                        <td class="zeit"><?= html(substr($eintrag['ende'], 0, 5)) ?></td>
                                        <td class="zeit"><?= (int) $eintrag['pause_minuten'] ?> min</td>
                                        <td class="zeit netto"><?= html(dauerAnzeigen((int) $eintrag['netto_minuten'])) ?></td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                <?php endif; ?>
            </div>
        </section>
    </div>
</main>
</body>
</html>
