-- =====================================================================
-- TEMPLATE SQL GENERIQUE - DATABRICKS
-- Usage : base reutilisable pour les projets Data Analyst
-- Plateforme : Databricks SQL / Free Edition
--
-- IMPORTANT :
-- 1. Remplacer tous les elements entre <CHEVRONS>.
-- 2. Adapter les types et les colonnes aux fichiers sources.
-- 3. Executer les blocs progressivement et verifier chaque resultat.
-- 4. Ce fichier est un MODELE : il n'est pas executable tel quel.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 0. ENVIRONNEMENT : CATALOGUE, SCHEMA ET VOLUME
-- ---------------------------------------------------------------------
-- Remplacer <CATALOGUE> par le catalogue cible.
-- Remplacer <SCHEMA> par le nom du projet.
-- Le volume sert a deposer les fichiers CSV.

USE CATALOG <CATALOGUE>;

CREATE SCHEMA IF NOT EXISTS <SCHEMA>;

USE SCHEMA <SCHEMA>;

CREATE VOLUME IF NOT EXISTS <NOM_VOLUME>;

-- Exemple de chemin :
-- /Volumes/<CATALOGUE>/<SCHEMA>/<NOM_VOLUME>/
-- Deposer les fichiers sources dans ce volume.


-- ---------------------------------------------------------------------
-- 1. EXPLORATION DES FICHIERS SOURCES
-- ---------------------------------------------------------------------
-- Adapter le chemin et le nom du fichier.
-- Ces commandes permettent de verifier le contenu avant de creer les tables.

-- Apercu d'un CSV :
-- SELECT *
-- FROM read_files(
--   '/Volumes/<CATALOGUE>/<SCHEMA>/<NOM_VOLUME>/<FICHIER>.csv',
--   format => 'csv',
--   header => true,
--   delimiter => ';'
-- )
-- LIMIT 10;

-- Compter les lignes d'un fichier :
-- SELECT COUNT(*) AS nombre_lignes
-- FROM read_files(
--   '/Volumes/<CATALOGUE>/<SCHEMA>/<NOM_VOLUME>/<FICHIER>.csv',
--   format => 'csv',
--   header => true,
--   delimiter => ';'
-- );


-- ---------------------------------------------------------------------
-- 2. CREATION DES TABLES
-- ---------------------------------------------------------------------
-- Reproduire ce modele pour chaque table du projet.
--
-- Bonnes pratiques :
-- - Choisir un type adapte a chaque colonne.
-- - Utiliser STRING pour les codes pouvant contenir des zeros initiaux.
-- - Definir NOT NULL uniquement si la donnee est obligatoire.
-- - Identifier les cles primaires (PK) et etrangeres (FK).
-- - Creer les tables parentes avant les tables qui en dependent.
--
-- Dans Databricks, les contraintes PK/FK peuvent etre informatives :
-- ne pas supposer qu'elles controlent automatiquement l'integrite.
-- Prevoir des requetes de verification (section 6).

CREATE OR REPLACE TABLE <TABLE_EXEMPLE> (
    <COLONNE_ID>       INTEGER NOT NULL,
    <COLONNE_TEXTE>    STRING,
    <COLONNE_DATE>     DATE,
    <COLONNE_MONTANT>  DOUBLE
    -- Ajouter les autres colonnes ici.
    -- Ajouter les contraintes adaptees au projet si necessaire.
);

-- Exemple de contrainte CHECK :
-- ALTER TABLE <TABLE_EXEMPLE>
-- ADD CONSTRAINT <NOM_CONTRAINTE>
-- CHECK (<COLONNE_MONTANT> IS NULL OR <COLONNE_MONTANT> >= 0);


-- ---------------------------------------------------------------------
-- 3. IMPORTATION DES FICHIERS CSV
-- ---------------------------------------------------------------------
-- Adapter :
-- - le chemin du fichier ;
-- - le nom de la table cible ;
-- - la liste et l'ordre des colonnes ;
-- - les types dans schema ;
-- - le separateur (souvent ';' ou ',').
--
-- Important : les colonnes du SELECT doivent correspondre a l'ordre
-- des colonnes de la table cible.
--
-- Exemple generique :

-- INSERT INTO <TABLE_EXEMPLE>
-- SELECT *
-- FROM read_files(
--   '/Volumes/<CATALOGUE>/<SCHEMA>/<NOM_VOLUME>/<FICHIER>.csv',
--   format => 'csv',
--   header => true,
--   delimiter => ';',
--   schema => '<COLONNE_ID> INT, <COLONNE_TEXTE> STRING, <COLONNE_DATE> DATE, <COLONNE_MONTANT> DOUBLE'
-- );

-- Si les colonnes du CSV ne sont pas dans le meme ordre que la table,
-- indiquer explicitement les colonnes dans INSERT et SELECT.


-- ---------------------------------------------------------------------
-- 4. CREATION DE VUES
-- ---------------------------------------------------------------------
-- Une vue permet de reutiliser une requete sans stocker une nouvelle table.
-- Adapter les colonnes, calculs et jointures au besoin.

-- CREATE OR REPLACE VIEW <NOM_VUE> AS
-- SELECT
--     <COLONNE_1>,
--     <COLONNE_2>,
--     <COLONNE_1> + <COLONNE_2> AS <COLONNE_CALCULEE>
-- FROM <TABLE_EXEMPLE>;


-- ---------------------------------------------------------------------
-- 5. CONTROLE DES VOLUMES DE DONNEES
-- ---------------------------------------------------------------------
-- Verifier que les imports ont bien fonctionne.
-- Repeter pour chaque table.

SELECT COUNT(*) AS nombre_lignes
FROM <TABLE_EXEMPLE>;

-- Apercu des donnees :
-- SELECT * FROM <TABLE_EXEMPLE> LIMIT 10;

-- Verifier les valeurs distinctes :
-- SELECT DISTINCT <COLONNE_TEXTE>
-- FROM <TABLE_EXEMPLE>
-- ORDER BY <COLONNE_TEXTE>;


-- ---------------------------------------------------------------------
-- 6. CONTROLES D'INTEGRITE
-- ---------------------------------------------------------------------
-- A. Recherche de doublons sur une cle primaire.
-- Le resultat attendu est aucune ligne.

-- SELECT <COLONNE_ID>, COUNT(*) AS nombre
-- FROM <TABLE_EXEMPLE>
-- GROUP BY <COLONNE_ID>
-- HAVING COUNT(*) > 1;


-- B. Recherche de valeurs manquantes sur une colonne obligatoire.

-- SELECT COUNT(*) AS valeurs_manquantes
-- FROM <TABLE_EXEMPLE>
-- WHERE <COLONNE_OBLIGATOIRE> IS NULL;


-- C. Recherche de lignes orphelines avec une cle etrangere.
-- Exemple : une table enfant reference une table parente.

-- SELECT COUNT(*) AS lignes_sans_correspondance
-- FROM <TABLE_ENFANT> e
-- LEFT JOIN <TABLE_PARENTE> p
--   ON e.<CLE_ETRANGERE> = p.<CLE_PRIMAIRE>
-- WHERE p.<CLE_PRIMAIRE> IS NULL;


-- D. Verification des doublons sur une combinaison de colonnes.

-- SELECT <COLONNE_1>, <COLONNE_2>, COUNT(*) AS nombre
-- FROM <TABLE_EXEMPLE>
-- GROUP BY <COLONNE_1>, <COLONNE_2>
-- HAVING COUNT(*) > 1;


-- ---------------------------------------------------------------------
-- 7. CONTROLES DE QUALITE DES DONNEES
-- ---------------------------------------------------------------------
-- A. Valeurs numeriques negatives ou incoherentes.

-- SELECT COUNT(*) AS valeurs_invalides
-- FROM <TABLE_EXEMPLE>
-- WHERE <COLONNE_NUMERIQUE> < 0;


-- B. Dates manquantes ou incoherentes.

-- SELECT COUNT(*) AS dates_manquantes
-- FROM <TABLE_EXEMPLE>
-- WHERE <COLONNE_DATE> IS NULL;

-- SELECT *
-- FROM <TABLE_EXEMPLE>
-- WHERE <COLONNE_DATE> > CURRENT_DATE();


-- C. Repartition des valeurs d'une colonne.

-- SELECT <COLONNE_CATEGORIELLE>, COUNT(*) AS nombre
-- FROM <TABLE_EXEMPLE>
-- GROUP BY <COLONNE_CATEGORIELLE>
-- ORDER BY nombre DESC;


-- D. Statistiques descriptives.

-- SELECT
--     COUNT(*) AS nombre_lignes,
--     COUNT(<COLONNE_NUMERIQUE>) AS valeurs_renseignees,
--     MIN(<COLONNE_NUMERIQUE>) AS minimum,
--     MAX(<COLONNE_NUMERIQUE>) AS maximum,
--     AVG(<COLONNE_NUMERIQUE>) AS moyenne
-- FROM <TABLE_EXEMPLE>;


-- ---------------------------------------------------------------------
-- 8. CONTROLES DES TABLES ET DE LEUR STRUCTURE
-- ---------------------------------------------------------------------
-- Afficher la structure d'une table :
-- DESCRIBE TABLE <TABLE_EXEMPLE>;

-- Afficher les informations detaillees :
-- DESCRIBE DETAIL <TABLE_EXEMPLE>;

-- Afficher le SQL de creation :
-- SHOW CREATE TABLE <TABLE_EXEMPLE>;

-- Lister les tables du schema :
-- SHOW TABLES;


-- ---------------------------------------------------------------------
-- 9. BONNES PRATIQUES AVANT DE TERMINER UN PROJET
-- ---------------------------------------------------------------------
-- [ ] Les fichiers sources sont identifies et conserves.
-- [ ] Les tables ont des noms explicites.
-- [ ] Les types de donnees sont adaptes.
-- [ ] Les imports ont ete verifies avec COUNT(*).
-- [ ] Les doublons ont ete controles.
-- [ ] Les valeurs manquantes ont ete analysees.
-- [ ] Les relations entre tables ont ete controlees.
-- [ ] Les anomalies sont documentees et expliquees.
-- [ ] Les vues sont documentees.
-- [ ] Le script a ete teste bloc par bloc.
-- [ ] Les donnees sensibles ne sont pas publiees sur GitHub.


-- =====================================================================
-- FIN DU TEMPLATE
-- =====================================================================
