/* =========================================================
   lab7_transactions_securite.sql
   Transactions, isolation, verrous, sécurité (MySQL 8 / InnoDB)
   ========================================================= */

-- =========================
-- Étape 1 : Base
-- =========================
DROP DATABASE IF EXISTS banque_demo;

CREATE DATABASE banque_demo
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE banque_demo;

-- =========================
-- Étape 2 : Table
-- =========================
CREATE TABLE compte (
  id INT AUTO_INCREMENT PRIMARY KEY,
  titulaire VARCHAR(100) NOT NULL,
  solde DECIMAL(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB;

SHOW CREATE TABLE compte\G

-- =========================
-- Étape 3 : Données
-- =========================
INSERT INTO compte (titulaire, solde) VALUES
  ('Alice', 1000.00),
  ('Bob',   500.00);

SELECT * FROM compte;

-- =========================
-- Étape 4 : Transaction COMMIT
-- =========================
START TRANSACTION;

UPDATE compte SET solde = solde - 200.00 WHERE titulaire='Alice';
UPDATE compte SET solde = solde + 200.00 WHERE titulaire='Bob';

COMMIT;

SELECT * FROM compte;

-- =========================
-- Étape 5 : Transaction ROLLBACK
-- =========================
START TRANSACTION;

UPDATE compte SET solde = solde - 2000.00 WHERE titulaire='Alice';
UPDATE compte SET solde = solde + 2000.00 WHERE titulaire='Bob';

ROLLBACK;

SELECT * FROM compte;

-- =========================================================
-- Étape 6 : Niveaux d’isolation (À FAIRE EN 2 SESSIONS)
-- =========================================================
/*
SESSION 1 (CMD #1):
  USE banque_demo;
  SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
  START TRANSACTION;
  SELECT solde FROM compte WHERE titulaire='Alice';

SESSION 2 (CMD #2):
  USE banque_demo;
  UPDATE compte SET solde = solde + 100.00 WHERE titulaire='Alice';
  COMMIT;

SESSION 1 (sans COMMIT avant):
  SELECT solde FROM compte WHERE titulaire='Alice';
  COMMIT;

Répéter pareil avec :
  SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
Puis optionnel :
  SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
*/

-- =========================================================
-- Étape 7 : Verrous explicites (À FAIRE EN 2 SESSIONS)
-- =========================================================
/*
SESSION 1:
  USE banque_demo;
  START TRANSACTION;
  SELECT * FROM compte WHERE titulaire='Alice' FOR UPDATE;
  -- (NE PAS COMMIT TOUT DE SUITE)

SESSION 2 (doit se bloquer):
  USE banque_demo;
  UPDATE compte SET solde = solde + 10.00 WHERE titulaire='Alice';

SESSION 1 (débloque SESSION 2):
  COMMIT;
*/

-- =========================================================
-- Étape 8 : Sécurisation (utilisateur + privilèges)
-- =========================================================

-- Recréation propre (évite les problèmes d’Access denied)
DROP USER IF EXISTS 'app_user'@'localhost';

CREATE USER 'app_user'@'localhost' IDENTIFIED BY 'P@ssw0rd!';

GRANT SELECT, INSERT, UPDATE
ON banque_demo.compte
TO 'app_user'@'localhost';

FLUSH PRIVILEGES;

-- Test à faire en dehors du script (dans CMD):
-- "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -h localhost -u app_user -p banque_demo
-- Puis dans mysql> :
--   DELETE FROM compte WHERE id=2;   -- doit être refusé (capture)

-- Révocation d’un droit
REVOKE UPDATE ON banque_demo.compte FROM 'app_user'@'localhost';
FLUSH PRIVILEGES;

-- Vérification (optionnel)
SHOW GRANTS FOR 'app_user'@'localhost';
