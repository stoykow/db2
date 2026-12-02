-- MariaDB führt diese Datei beim ersten Start mit leerem Datenvolume aus.
-- Der Stack legt die Datenbank witze_api vorher an.
SET NAMES utf8mb4;
USE witze_api;

CREATE TABLE witze (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    frage VARCHAR(255) NOT NULL,
    pointe VARCHAR(255) NOT NULL,
    PRIMARY KEY (id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

-- Die festen IDs machen die Beispiele im Unterricht nachvollziehbar.
INSERT INTO witze (id, frage, pointe) VALUES
    (1, 'Warum war die Datenbank so ordentlich?', 'Sie hatte jede Zeile im Griff.'),
    (2, 'Warum trafen sich zwei Tabellen zum Mittagessen?', 'Sie hatten einen gemeinsamen Schlüssel.'),
    (3, 'Was sagt der Browser zum Server, wenn er einen Witz lesen will?', 'GET doch mal zur Pointe.'),
    (4, 'Warum nahm der Programmierer eine Leiter mit?', 'Er wollte eine Ebene höher debuggen.'),
    (5, 'Was macht eine Datenbank am Ende eines guten Arbeitstags?', 'Sie sagt COMMIT und geht nach Hause.'),
    (6, 'Was sagt ein Laptop nach einem langen Tag?', 'Ich brauche eine Ladepause.'),
    (7, 'Warum packte die Tabelle einen Ersatzkoffer?', 'Für alle Fälle hatte sie ein Backup.'),
    (8, 'Warum kam der Computer zu spät?', 'Er hing im Datenstau.'),
    (9, 'Warum findet der Index einen Witz so schnell?', 'Er weiß, wo die Pointe steht.'),
    (10, 'Was sagt der Server zu einer besonders guten Anfrage?', '200, alles in Ordnung.');
