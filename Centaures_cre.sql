/*
================================================================================
  Centaures_cre.sql
  Création du schéma relationnel de la base de données Centaures
  (domaines et tables)
--------------------------------------------------------------------------------
  Cours IFT187 – TD06 – Modèle logique de données
  SGBD : PostgreSQL
--------------------------------------------------------------------------------
  Choix de mise en œuvre
  - Chaque entité devient une table ; son identifiant devient la clé primaire.
  - Une association 1,1 – 0,N devient une clé étrangère dans la table du côté 1,1.
  - Une association N – N devient une table dont la clé primaire
    réunit les identifiants des entités reliées.
  - Une entité faible reçoit l'identifiant de l'entité dont elle dépend.
  - Spécialisations XT  : une table pour l'entité générique
    et une table par entité spécialisée . Une colonne
    « nature » (P ou V) et une clé étrangère  garantissent
    l'exclusivité (X). La totalité (T) sera garantie par un déclencheur.
================================================================================
*/

DROP SCHEMA IF EXISTS "Centaures" CASCADE;
CREATE SCHEMA "Centaures";
SET search_path TO "Centaures";

-- =============================================================================
-- DOMAINES
-- =============================================================================

-- Identifiant numérique
CREATE DOMAIN Identifiant AS INTEGER
  CHECK (VALUE > 0);

-- Numéro séquentiel d'un paiement à l'intérieur d'une commande
CREATE DOMAIN No_paiement AS SMALLINT
  CHECK (VALUE >= 1);

-- Code d'un type d'adresse
CREATE DOMAIN Code_type AS VARCHAR(10)
  CHECK (VALUE ~ '^[A-Z]{2,10}$');

-- Nom, prénom, libellé, ville, pays
CREATE DOMAIN Nom AS VARCHAR(60)
  CHECK (length(trim(VALUE)) > 0);

-- Texte libre
CREATE DOMAIN Texte AS VARCHAR(500)
  CHECK (length(trim(VALUE)) > 0);

-- Adresse de courriel
CREATE DOMAIN Courriel AS VARCHAR(254)
  CHECK (VALUE ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$');

-- Numéro de téléphone
CREATE DOMAIN Telephone AS VARCHAR(20)
  CHECK (VALUE ~ '^\+?[0-9 ()-]{7,20}$');

-- Code postal
CREATE DOMAIN Code_postal AS VARCHAR(10)
  CHECK (VALUE ~ '^[A-Za-z0-9 -]{3,10}$');

-- URL de distribution d'un produit virtuel
CREATE DOMAIN Url AS VARCHAR(500)
  CHECK (VALUE ~ '^https?://[^[:space:]]+$');

-- Montant en dollars  : positif ou nul
CREATE DOMAIN Montant AS NUMERIC(10,2)
  CHECK (VALUE >= 0);

-- Montant d'un paiement : strictement positif
CREATE DOMAIN Montant_positif AS NUMERIC(10,2)
  CHECK (VALUE > 0);

-- Quantité commandée ou livrée : strictement positive
CREATE DOMAIN Quantite AS INTEGER
  CHECK (VALUE > 0);

-- Quantité en stock ou seuil minimal : positif ou nul
CREATE DOMAIN Quantite_stock AS INTEGER
  CHECK (VALUE >= 0);

-- Poids (kg) ou volume (dm³) : strictement positif
CREATE DOMAIN Mesure AS NUMERIC(10,3)
  CHECK (VALUE > 0);

-- Nombre d'étoiles d'une évaluation (CT.07)
CREATE DOMAIN Etoiles AS SMALLINT
  CHECK (VALUE BETWEEN 1 AND 5);

-- Nature d'un produit ou d'une adresse
CREATE DOMAIN Nature AS CHAR(1)
  CHECK (VALUE IN ('P', 'V'));

-- Mode de paiement
CREATE DOMAIN Mode_paiement AS VARCHAR(20)
  CHECK (VALUE IN ('carte', 'virement', 'comptant', 'cheque'));

-- =============================================================================
-- TABLES
-- =============================================================================

-- ---------------------------------------------------------------- Clients ----

CREATE TABLE Client
(
  no_client         Identifiant  NOT NULL,
  nom_client        Nom          NOT NULL,
  prenom_client     Nom          NOT NULL,
  courriel_client   Courriel     NOT NULL,
  telephone_client  Telephone    NOT NULL,
  CONSTRAINT Client_cc0 PRIMARY KEY (no_client),
  CONSTRAINT Client_cc1 UNIQUE (courriel_client)
);

CREATE TABLE Type_adresse
(
  code_type     Code_type  NOT NULL,
  libelle_type  Nom        NOT NULL,
  CONSTRAINT Type_adresse_cc0 PRIMARY KEY (code_type),
  CONSTRAINT Type_adresse_cc1 UNIQUE (libelle_type)
);

-- Entité faible
CREATE TABLE Adresse
(
  no_client   Identifiant  NOT NULL,
  code_type   Code_type    NOT NULL,
  nature      Nature       NOT NULL,
  date_ajout  DATE         NOT NULL DEFAULT CURRENT_DATE,
  CONSTRAINT Adresse_cc0 PRIMARY KEY (no_client, code_type),
  CONSTRAINT Adresse_cc1 UNIQUE (no_client, code_type, nature),
  CONSTRAINT Adresse_cr0 FOREIGN KEY (no_client) REFERENCES Client (no_client),
  CONSTRAINT Adresse_cr1 FOREIGN KEY (code_type) REFERENCES Type_adresse (code_type)
);

CREATE TABLE Adresse_physique
(
  no_client    Identifiant  NOT NULL,
  code_type    Code_type    NOT NULL,
  nature       Nature       NOT NULL DEFAULT 'P',
  rue          Texte        NOT NULL,
  ville        Nom          NOT NULL,
  code_postal  Code_postal  NOT NULL,
  pays         Nom          NOT NULL,
  CONSTRAINT Adresse_physique_cc0 PRIMARY KEY (no_client, code_type),
  CONSTRAINT Adresse_physique_nature CHECK (nature = 'P'),
  CONSTRAINT Adresse_physique_cr0 FOREIGN KEY (no_client, code_type, nature)
    REFERENCES Adresse (no_client, code_type, nature)
);

CREATE TABLE Adresse_virtuelle
(
  no_client           Identifiant  NOT NULL,
  code_type           Code_type    NOT NULL,
  nature              Nature       NOT NULL DEFAULT 'V',
  courriel_livraison  Courriel     NOT NULL,
  CONSTRAINT Adresse_virtuelle_cc0 PRIMARY KEY (no_client, code_type),
  CONSTRAINT Adresse_virtuelle_nature CHECK (nature = 'V'),
  CONSTRAINT Adresse_virtuelle_cr0 FOREIGN KEY (no_client, code_type, nature)
    REFERENCES Adresse (no_client, code_type, nature)
);

-- --------------------------------------------------------------- Produits ----

CREATE TABLE Produit
(
  no_produit   Identifiant  NOT NULL,
  nom_produit  Nom          NOT NULL,
  description  Texte            NULL,
  prix         Montant      NOT NULL,
  nature       Nature       NOT NULL,
  CONSTRAINT Produit_cc0 PRIMARY KEY (no_produit),
  CONSTRAINT Produit_cc1 UNIQUE (no_produit, nature)
);

CREATE TABLE Produit_physique
(
  no_produit  Identifiant  NOT NULL,
  nature      Nature       NOT NULL DEFAULT 'P',
  poids       Mesure       NOT NULL,
  volume      Mesure       NOT NULL,
  CONSTRAINT Produit_physique_cc0 PRIMARY KEY (no_produit),
  CONSTRAINT Produit_physique_nature CHECK (nature = 'P'),
  CONSTRAINT Produit_physique_cr0 FOREIGN KEY (no_produit, nature)
    REFERENCES Produit (no_produit, nature)
);

CREATE TABLE Produit_virtuel
(
  no_produit        Identifiant  NOT NULL,
  nature            Nature       NOT NULL DEFAULT 'V',
  url_distribution  Url          NOT NULL,
  CONSTRAINT Produit_virtuel_cc0 PRIMARY KEY (no_produit),
  CONSTRAINT Produit_virtuel_nature CHECK (nature = 'V'),
  CONSTRAINT Produit_virtuel_cr0 FOREIGN KEY (no_produit, nature)
    REFERENCES Produit (no_produit, nature)
);

CREATE TABLE Entrepot
(
  no_entrepot       Identifiant  NOT NULL,
  nom_entrepot      Nom          NOT NULL,
  adresse_entrepot  Texte        NOT NULL,
  CONSTRAINT Entrepot_cc0 PRIMARY KEY (no_entrepot)
);

-- Association STOCKER
CREATE TABLE Stocker
(
  no_produit           Identifiant     NOT NULL,
  no_entrepot          Identifiant     NOT NULL,
  quantite_disponible  Quantite_stock  NOT NULL DEFAULT 0,
  seuil_minimal        Quantite_stock  NOT NULL DEFAULT 0,
  CONSTRAINT Stocker_cc0 PRIMARY KEY (no_produit, no_entrepot),
  CONSTRAINT Stocker_cr0 FOREIGN KEY (no_produit) REFERENCES Produit_physique (no_produit),
  CONSTRAINT Stocker_cr1 FOREIGN KEY (no_entrepot) REFERENCES Entrepot (no_entrepot)
);

-- -------------------------------------------------- Commandes et paiements ----

-- Association PASSER  -> clé étrangère no_client
CREATE TABLE Commande
(
  no_commande      Identifiant  NOT NULL,
  date_commande    DATE         NOT NULL DEFAULT CURRENT_DATE,
  tarif_livraison  Montant      NOT NULL,
  no_client        Identifiant  NOT NULL,
  CONSTRAINT Commande_cc0 PRIMARY KEY (no_commande),
  CONSTRAINT Commande_cr0 FOREIGN KEY (no_client) REFERENCES Client (no_client)
);

-- Association CONTENIR
CREATE TABLE Contenir
(
  no_commande         Identifiant  NOT NULL,
  no_produit          Identifiant  NOT NULL,
  quantite_commandee  Quantite     NOT NULL,
  prix_unitaire       Montant      NOT NULL,
  CONSTRAINT Contenir_cc0 PRIMARY KEY (no_commande, no_produit),
  CONSTRAINT Contenir_cr0 FOREIGN KEY (no_commande) REFERENCES Commande (no_commande),
  CONSTRAINT Contenir_cr1 FOREIGN KEY (no_produit) REFERENCES Produit (no_produit)
);

-- Entité faible
CREATE TABLE Paiement
(
  no_commande    Identifiant      NOT NULL,
  no_paiement    No_paiement      NOT NULL,
  date_paiement  DATE             NOT NULL DEFAULT CURRENT_DATE,
  montant        Montant_positif  NOT NULL,
  mode_paiement  Mode_paiement    NOT NULL,
  CONSTRAINT Paiement_cc0 PRIMARY KEY (no_commande, no_paiement),
  CONSTRAINT Paiement_cr0 FOREIGN KEY (no_commande) REFERENCES Commande (no_commande)
);

-- ------------------------------------------------------------- Livraisons ----

CREATE TABLE Transporteur
(
  no_transporteur         Identifiant  NOT NULL,
  nom_transporteur        Nom          NOT NULL,
  courriel_transporteur   Courriel     NOT NULL,
  telephone_transporteur  Telephone    NOT NULL,
  CONSTRAINT Transporteur_cc0 PRIMARY KEY (no_transporteur),
  CONSTRAINT Transporteur_cc1 UNIQUE (courriel_transporteur)
);

-- Associations EFFECTUER et DESTINER  -> clés étrangères
CREATE TABLE Livraison
(
  no_livraison     Identifiant  NOT NULL,
  date_prevue      DATE         NOT NULL,
  date_effective   DATE             NULL,
  no_transporteur  Identifiant  NOT NULL,
  no_client        Identifiant  NOT NULL,
  code_type        Code_type    NOT NULL,
  CONSTRAINT Livraison_cc0 PRIMARY KEY (no_livraison),
  CONSTRAINT Livraison_cr0 FOREIGN KEY (no_transporteur)
    REFERENCES Transporteur (no_transporteur),
  CONSTRAINT Livraison_cr1 FOREIGN KEY (no_client, code_type)
    REFERENCES Adresse_physique (no_client, code_type)
);

-- Association ternaire LIVRER
-- La clé étrangère vers Contenir garantit qu'un produit livré fait partie
-- de la commande
CREATE TABLE Livrer
(
  no_livraison     Identifiant  NOT NULL,
  no_commande      Identifiant  NOT NULL,
  no_produit       Identifiant  NOT NULL,
  quantite_livree  Quantite     NOT NULL,
  CONSTRAINT Livrer_cc0 PRIMARY KEY (no_livraison, no_commande, no_produit),
  CONSTRAINT Livrer_cr0 FOREIGN KEY (no_livraison) REFERENCES Livraison (no_livraison),
  CONSTRAINT Livrer_cr1 FOREIGN KEY (no_commande, no_produit)
    REFERENCES Contenir (no_commande, no_produit),
  CONSTRAINT Livrer_cr2 FOREIGN KEY (no_produit) REFERENCES Produit_physique (no_produit)
);

-- --------------------------------------------- Évaluations, recommandations ----

CREATE TABLE Evaluer
(
  no_client        Identifiant  NOT NULL,
  no_produit       Identifiant  NOT NULL,
  nb_etoiles       Etoiles      NOT NULL,
  commentaire      Texte            NULL,
  date_evaluation  DATE         NOT NULL DEFAULT CURRENT_DATE,
  CONSTRAINT Evaluer_cc0 PRIMARY KEY (no_client, no_produit),
  CONSTRAINT Evaluer_cr0 FOREIGN KEY (no_client) REFERENCES Client (no_client),
  CONSTRAINT Evaluer_cr1 FOREIGN KEY (no_produit) REFERENCES Produit (no_produit)
);

CREATE TABLE Recommander
(
  no_client            Identifiant  NOT NULL,
  no_produit           Identifiant  NOT NULL,
  date_recommandation  DATE         NOT NULL DEFAULT CURRENT_DATE,
  CONSTRAINT Recommander_cc0 PRIMARY KEY (no_client, no_produit),
  CONSTRAINT Recommander_cr0 FOREIGN KEY (no_client) REFERENCES Client (no_client),
  CONSTRAINT Recommander_cr1 FOREIGN KEY (no_produit) REFERENCES Produit (no_produit)
);


