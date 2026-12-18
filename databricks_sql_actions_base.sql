-- ============================================================================
--  🟦 TEMPLATE SQL GENERIQUE - DATABRICKS
--  Bibliotheque de commandes reutilisables pour les projets Data Analyst
-- ============================================================================
--
--  🟦 SECTIONS       : titres principaux et organisation du script
--  🟩 ACTIONS        : commandes a adapter et executer
--  🟨 CONSEILS       : bonnes pratiques et points de vigilance
--  🟥 CONTROLES      : verifications a effectuer
--
--  IMPORTANT : ce fichier est un MODELE. Remplacer les elements <...>
--  avant execution. Executer les blocs progressivement.
-- ============================================================================


-- ============================================================================
--  🟦 00 - ENVIRONNEMENT : CATALOGUE, SCHEMA ET VOLUME
-- ============================================================================
-- 🟨 Adapter les noms au projet.
-- 🟩 Le volume sert a deposer les fichiers CSV.

USE CATALOG <CATALOGUE>;

CREATE SCHEMA IF NOT EXISTS <SCHEMA>;

USE SCHEMA <SCHEMA>;

CREATE VOLUME IF NOT EXISTS <NOM_VOLUME>;

-- 🟨 Chemin des fichiers :
-- /Volumes/<CATALOGUE>/<SCHEMA>/<NOM_VOLUME>/


-- ============================================================================
--  🟦 01 - EXPLORATION DES FICHIERS SOURCES
-- ============================================================================
-- 🟩 Apercu d'un fichier CSV :

-- SELECT *
-- FROM read_files(
--   '/Volumes/<CATALOGUE>/<SCHEMA>/<NOM_VOLUME>/<FICHIER>.csv',
--   format => 'csv',
--   header => true,
--   delimiter => ';'
-- )
-- LIMIT 10;

-- 🟩 Compter les lignes du fichier :

-- SELECT COUNT(*) AS nombre_lignes
-- FROM read_files(
--   '/Volumes/<CATALOGUE>/<SCHEMA>/<NOM_VOLUME>/<FICHIER>.csv',
--   format => 'csv',
--   header => true,
--   delimiter => ';'
-- );


-- ============================================================================
--  🟦 02 - CREATION DES TABLES
-- ============================================================================
-- 🟨 Bonnes pratiques :
--     - Choisir un type adapte a chaque colonne.
--     - Utiliser STRING pour les codes avec zeros initiaux.
--     - Utiliser NOT NULL uniquement si la donnee est obligatoire.
--     - Identifier les cles primaires (PK) et etrangeres (FK).
--     - Creer les tables parentes avant les tables dependantes.
--
-- 🟩 Modele de creation :

CREATE OR REPLACE TABLE <TABLE_EXEMPLE> (
    <COLONNE_ID>       INTEGER NOT NULL,
    <COLONNE_TEXTE>    STRING,
    <COLONNE_DATE>     DATE,
    <COLONNE_MONTANT>  DOUBLE
);

-- 🟩 Exemple de contrainte CHECK :
-- ALTER TABLE <TABLE_EXEMPLE>
-- ADD CONSTRAINT <NOM_CONTRAINTE>
-- CHECK (<COLONNE_MONTANT> IS NULL OR <COLONNE_MONTANT> >= 0);

-- 🟥 Attention : dans Databricks, les contraintes PK/FK peuvent etre
-- informatives. Prevoir des requetes de controle de l'integrite.


-- ============================================================================
--  🟦 03 - IMPORTATION DES FICHIERS CSV
-- ============================================================================
-- 🟨 A adapter :
--     - chemin et nom du fichier ;
--     - table cible ;
--     - noms, ordre et types des colonnes ;
--     - separateur : ';' ou ',' selon le fichier.
--
-- 🟩 Exemple generique :

-- INSERT INTO <TABLE_EXEMPLE>
-- SELECT *
-- FROM read_files(
--   '/Volumes/<CATALOGUE>/<SCHEMA>/<NOM_VOLUME>/<FICHIER>.csv',
--   format => 'csv',
--   header => true,
--   delimiter => ';',
--   schema => '<COLONNE_ID> INT, <COLONNE_TEXTE> STRING, <COLONNE_DATE> DATE, <COLONNE_MONTANT> DOUBLE'
-- );

-- 🟥 Attention : les colonnes du SELECT doivent correspondre a l'ordre
-- des colonnes de la table cible. Sinon, preciser les colonnes explicitement.


-- ============================================================================
--  🟦 04 - CREATION DE VUES
-- ============================================================================
-- 🟨 Une vue permet de reutiliser une requete sans creer une nouvelle table.
--
-- 🟩 Modele :

-- CREATE OR REPLACE VIEW <NOM_VUE> AS
-- SELECT
--     <COLONNE_1>,
--     <COLONNE_2>,
--     <COLONNE_1> + <COLONNE_2> AS <COLONNE_CALCULEE>
-- FROM <TABLE_EXEMPLE>;


-- ============================================================================
--  🟦 05 - CONTROLE DES VOLUMES DE DONNEES
-- ============================================================================
-- 🟥 Verifier que les imports ont bien fonctionne.
--
-- 🟩 Nombre de lignes :

SELECT COUNT(*) AS nombre_lignes
FROM <TABLE_EXEMPLE>;

-- 🟩 Apercu :
-- SELECT * FROM <TABLE_EXEMPLE> LIMIT 10;

-- 🟩 Valeurs distinctes :
-- SELECT DISTINCT <COLONNE_TEXTE>
-- FROM <TABLE_EXEMPLE>
-- ORDER BY <COLONNE_TEXTE>;


-- ============================================================================
--  🟦 06 - CONTROLES D'INTEGRITE
-- ============================================================================
-- 🟥 A. Recherche de doublons sur une cle primaire.
-- Attendu : aucune ligne.

-- SELECT <COLONNE_ID>, COUNT(*) AS nombre
-- FROM <TABLE_EXEMPLE>
-- GROUP BY <COLONNE_ID>
-- HAVING COUNT(*) > 1;


-- 🟥 B. Recherche de valeurs manquantes sur une colonne obligatoire.

-- SELECT COUNT(*) AS valeurs_manquantes
-- FROM <TABLE_EXEMPLE>
-- WHERE <COLONNE_OBLIGATOIRE> IS NULL;


-- 🟥 C. Recherche de lignes orphelines avec une cle etrangere.

-- SELECT COUNT(*) AS lignes_sans_correspondance
-- FROM <TABLE_ENFANT> e
-- LEFT JOIN <TABLE_PARENTE> p
--   ON e.<CLE_ETRANGERE> = p.<CLE_PRIMAIRE>
-- WHERE p.<CLE_PRIMAIRE> IS NULL;


-- 🟥 D. Doublons sur une combinaison de colonnes.

-- SELECT <COLONNE_1>, <COLONNE_2>, COUNT(*) AS nombre
-- FROM <TABLE_EXEMPLE>
-- GROUP BY <COLONNE_1>, <COLONNE_2>
-- HAVING COUNT(*) > 1;


-- ============================================================================
--  🟦 07 - CONTROLES DE QUALITE DES DONNEES
-- ============================================================================
-- 🟥 A. Valeurs numeriques negatives ou incoherentes.

-- SELECT COUNT(*) AS valeurs_invalides
-- FROM <TABLE_EXEMPLE>
-- WHERE <COLONNE_NUMERIQUE> < 0;


-- 🟥 B. Dates manquantes ou incoherentes.

-- SELECT COUNT(*) AS dates_manquantes
-- FROM <TABLE_EXEMPLE>
-- WHERE <COLONNE_DATE> IS NULL;

-- SELECT *
-- FROM <TABLE_EXEMPLE>
-- WHERE <COLONNE_DATE> > CURRENT_DATE();


-- 🟩 C. Repartition des valeurs d'une colonne.

-- SELECT <COLONNE_CATEGORIELLE>, COUNT(*) AS nombre
-- FROM <TABLE_EXEMPLE>
-- GROUP BY <COLONNE_CATEGORIELLE>
-- ORDER BY nombre DESC;


-- 🟩 D. Statistiques descriptives.

-- SELECT
--     COUNT(*) AS nombre_lignes,
--     COUNT(<COLONNE_NUMERIQUE>) AS valeurs_renseignees,
--     MIN(<COLONNE_NUMERIQUE>) AS minimum,
--     MAX(<COLONNE_NUMERIQUE>) AS maximum,
--     AVG(<COLONNE_NUMERIQUE>) AS moyenne
-- FROM <TABLE_EXEMPLE>;


-- ============================================================================
--  🟦 08 - VERIFICATION DES TABLES ET DE LEUR STRUCTURE
-- ============================================================================
-- 🟩 Structure d'une table :
-- DESCRIBE TABLE <TABLE_EXEMPLE>;

-- 🟩 Informations detaillees :
-- DESCRIBE DETAIL <TABLE_EXEMPLE>;

-- 🟩 SQL de creation :
-- SHOW CREATE TABLE <TABLE_EXEMPLE>;

-- 🟩 Lister les tables du schema :
-- SHOW TABLES;


-- ============================================================================
--  🟦 09 - CHECKLIST FINALE DU PROJET
-- ============================================================================
-- 🟩 [ ] Les fichiers sources sont identifies et conserves.
-- 🟩 [ ] Les tables ont des noms explicites.
-- 🟩 [ ] Les types de donnees sont adaptes.
-- 🟩 [ ] Les imports ont ete verifies avec COUNT(*).
-- 🟩 [ ] Les doublons ont ete controles.
-- 🟩 [ ] Les valeurs manquantes ont ete analysees.
-- 🟩 [ ] Les relations entre tables ont ete controlees.
-- 🟩 [ ] Les anomalies sont documentees et expliquees.
-- 🟩 [ ] Les vues sont documentees.
-- 🟩 [ ] Le script a ete teste bloc par bloc.
-- 🟥 [ ] Aucune donnee sensible n'est publiee sur GitHub.


-- ============================================================================
--  🟦 FIN DU TEMPLATE SQL GENERIQUE
-- ============================================================================
