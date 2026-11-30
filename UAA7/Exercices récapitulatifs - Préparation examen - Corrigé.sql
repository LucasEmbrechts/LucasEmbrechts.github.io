/*
	UAA7 – Exercices récapitulatifs (préparation à l'examen)
	Corrigé des exercices SQL
*/

/*
	LE RÉSEAU DE BUS
*/

CREATE TABLE Ligne (
	Numero INT,
	Nom VARCHAR(50) NOT NULL,
	Couleur VARCHAR(20),
	CONSTRAINT pk_ligne PRIMARY KEY (Numero),
	CONSTRAINT uq_ligne_nom UNIQUE (Nom)
);

CREATE TABLE Arret (
	Code CHAR(5),
	Nom VARCHAR(80) NOT NULL,
	Commune VARCHAR(50) NOT NULL,
	CONSTRAINT pk_arret PRIMARY KEY (Code)
);

CREATE TABLE Desserte (
	NumLigne INT,
	CodeArret CHAR(5),
	Ordre INT NOT NULL,
	CONSTRAINT pk_desserte PRIMARY KEY (NumLigne, CodeArret),
	CONSTRAINT fk_desserte_ligne FOREIGN KEY (NumLigne) REFERENCES Ligne(Numero) ON DELETE CASCADE,
	CONSTRAINT fk_desserte_arret FOREIGN KEY (CodeArret) REFERENCES Arret(Code),
	CONSTRAINT chk_desserte_ordre CHECK (Ordre >= 1)
);

-- Passage : la clé étrangère vers Desserte compte deux colonnes,
-- comme la clé primaire de Desserte.
CREATE TABLE Passage (
	NumLigne INT,
	CodeArret CHAR(5),
	Heure TIME,
	CONSTRAINT pk_passage PRIMARY KEY (NumLigne, CodeArret, Heure),
	CONSTRAINT fk_passage_desserte FOREIGN KEY (NumLigne, CodeArret) REFERENCES Desserte(NumLigne, CodeArret) ON DELETE CASCADE
);

-- NumLigne reste facultative : ON DELETE SET NULL doit pouvoir la vider.
CREATE TABLE Bus (
	Plaque CHAR(9),
	NbPlaces INT NOT NULL,
	Carburant VARCHAR(15) DEFAULT 'Diesel',
	DateService DATE NOT NULL,
	NumLigne INT,
	CONSTRAINT pk_bus PRIMARY KEY (Plaque),
	CONSTRAINT fk_bus_ligne FOREIGN KEY (NumLigne) REFERENCES Ligne(Numero) ON DELETE SET NULL,
	CONSTRAINT chk_bus_plaque CHECK (Plaque LIKE '_-___-___'),
	CONSTRAINT chk_bus_places CHECK (NbPlaces BETWEEN 20 AND 120),
	CONSTRAINT chk_bus_carburant CHECK (Carburant IN ('Diesel', 'Électrique', 'Hydrogène')),
	CONSTRAINT chk_bus_date CHECK (DateService >= '2005-01-01')
);

-- Double cascade : supprimer une ligne supprime ses dessertes (CASCADE Desserte -> Ligne),
-- mais ces dessertes sont référencées par des passages. Sans CASCADE Passage -> Desserte,
-- la suppression des dessertes, et donc de la ligne, serait refusée.

-- b) Mise à jour
ALTER TABLE Arret
ADD COLUMN Accessible BOOLEAN;

ALTER TABLE Arret
ADD CONSTRAINT uq_arret_nom_commune UNIQUE (Nom, Commune);

-- MySQL (NOT NULL à répéter) :
ALTER TABLE Arret
MODIFY Nom VARCHAR(120) NOT NULL;
-- PostgreSQL : ALTER TABLE Arret ALTER COLUMN Nom TYPE VARCHAR(120);

-- c) Suppression : Passage avant Desserte ; Desserte et Bus avant Ligne ; Desserte avant Arret
DROP TABLE Passage;
DROP TABLE Desserte;
DROP TABLE Bus;
DROP TABLE Arret;
DROP TABLE Ligne;

/*
	FAIRE ÉVOLUER UNE BASE EXISTANTE (troupe de théâtre)
*/

-- a) Clé étrangère oubliée
ALTER TABLE Comedien
ADD FOREIGN KEY (Troupe) REFERENCES Troupe(Id);

-- b)
ALTER TABLE Comedien
DROP COLUMN Fax;

-- c) MySQL (on redéclare toute la colonne) :
ALTER TABLE Comedien
MODIFY Gsm VARCHAR(20) NOT NULL;
-- PostgreSQL : ALTER TABLE Comedien ALTER COLUMN Gsm SET NOT NULL;

-- d)
ALTER TABLE Comedien
ADD CONSTRAINT uq_comedien_gsm UNIQUE (Gsm);

-- e)
ALTER TABLE Troupe
DROP CONSTRAINT chk_budget;
-- Avec MySQL 8 : ALTER TABLE Troupe DROP CHECK chk_budget;

-- f) La commande est refusée : les 25 comédiens déjà présents recevraient NULL
-- dans une colonne obligatoire. (MySQL, lui, remplit la colonne avec une chaîne vide.)
-- Solution : donner une valeur par défaut.
ALTER TABLE Comedien
ADD COLUMN Statut VARCHAR(10) NOT NULL DEFAULT 'Amateur';

/*
	LE RÉSEAU SOCIAL DE L'ÉCOLE (associations réflexives)
*/

-- « parraine » (1-N réflexive) : clé étrangère facultative vers la même table.
CREATE TABLE Membre (
	Pseudo VARCHAR(30),
	Nom VARCHAR(50) NOT NULL,
	Prenom VARCHAR(50) NOT NULL,
	DateInscription DATE NOT NULL,
	PseudoParrain VARCHAR(30),
	CONSTRAINT pk_membre PRIMARY KEY (Pseudo),
	CONSTRAINT fk_membre_parrain FOREIGN KEY (PseudoParrain) REFERENCES Membre(Pseudo) ON DELETE SET NULL,
	CONSTRAINT chk_membre_date CHECK (DateInscription >= '2026-09-01')
);

-- « suit » (N-N réflexive) : nouvelle table avec deux clés étrangères vers Membre.
CREATE TABLE Abonnement (
	PseudoSuiveur VARCHAR(30),
	PseudoSuivi VARCHAR(30),
	DateDebut DATE NOT NULL,
	CONSTRAINT pk_abonnement PRIMARY KEY (PseudoSuiveur, PseudoSuivi),
	CONSTRAINT fk_abonnement_suiveur FOREIGN KEY (PseudoSuiveur) REFERENCES Membre(Pseudo) ON DELETE CASCADE,
	CONSTRAINT fk_abonnement_suivi FOREIGN KEY (PseudoSuivi) REFERENCES Membre(Pseudo) ON DELETE CASCADE,
	CONSTRAINT chk_abonnement_soi CHECK (PseudoSuiveur <> PseudoSuivi)
);

/*
	LES VÉLOS PARTAGÉS – Transférer
	Types libres s'ils sont cohérents.
*/
CREATE TABLE Station (
	Code VARCHAR(10),
	Nom VARCHAR(80) NOT NULL,
	Capacite INT NOT NULL,
	CONSTRAINT pk_station PRIMARY KEY (Code),
	CONSTRAINT chk_station_capacite CHECK (Capacite BETWEEN 5 AND 40)
);

CREATE TABLE Velo (
	Numero INT,
	Modele VARCHAR(50) NOT NULL,
	DateService DATE NOT NULL,
	EstElectrique BOOLEAN NOT NULL, -- BIT accepté
	Etat VARCHAR(20) NOT NULL,
	CodeStation VARCHAR(10), -- facultative : vélo en circulation, et SET NULL
	CONSTRAINT pk_velo PRIMARY KEY (Numero),
	CONSTRAINT fk_velo_station FOREIGN KEY (CodeStation) REFERENCES Station(Code) ON DELETE SET NULL,
	CONSTRAINT chk_velo_etat CHECK (Etat IN ('disponible', 'en réparation', 'hors service'))
);

CREATE TABLE Abonne (
	Numero INT,
	Nom VARCHAR(50) NOT NULL,
	Prenom VARCHAR(50) NOT NULL,
	Gsm VARCHAR(20) NOT NULL,
	CONSTRAINT pk_abonne PRIMARY KEY (Numero),
	CONSTRAINT uq_abonne_gsm UNIQUE (Gsm)
);

CREATE TABLE Evaluation (
	NumAbonne INT,
	CodeStation VARCHAR(10),
	Note INT NOT NULL,
	Commentaire VARCHAR(255),
	CONSTRAINT pk_evaluation PRIMARY KEY (NumAbonne, CodeStation),
	CONSTRAINT fk_evaluation_abonne FOREIGN KEY (NumAbonne) REFERENCES Abonne(Numero) ON DELETE CASCADE,
	CONSTRAINT fk_evaluation_station FOREIGN KEY (CodeStation) REFERENCES Station(Code),
	CONSTRAINT chk_evaluation_note CHECK (Note BETWEEN 1 AND 5)
);
