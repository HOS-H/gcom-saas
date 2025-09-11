-- Script d'initialisation sans mot de passe
CREATE DATABASE IF NOT EXISTS gcom;
USE gcom;

-- Table des entreprises
CREATE TABLE IF NOT EXISTS entreprises (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(255) NOT NULL,
    contact_gerant VARCHAR(255) NOT NULL,
    telephone VARCHAR(50),
    pays VARCHAR(100) DEFAULT 'CM',
    devise VARCHAR(10) DEFAULT 'XAF',
    fuseau_horaire VARCHAR(50) DEFAULT 'Africa/Douala',
    adresse TEXT,
    ville VARCHAR(100),
    activite VARCHAR(255),
    plan VARCHAR(50) DEFAULT 'starter',
    actif BOOLEAN DEFAULT true,
    modules_actives JSON DEFAULT '{"restaurant": true, "billard": true, "bar": true, "stock": true, "caisse": true}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Table des utilisateurs (sans mot de passe requis)
CREATE TABLE IF NOT EXISTS utilisateurs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    entreprise_id INT NOT NULL,
    telephone VARCHAR(50) NOT NULL UNIQUE,
    mot_de_passe VARCHAR(255),  -- Peut être NULL
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255) NOT NULL,
    role ENUM('super_admin', 'admin_entreprise', 'manager', 'caissier', 'stockiste', 'serveur', 'comptable') DEFAULT 'caissier',
    actif BOOLEAN DEFAULT true,
    dernier_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (entreprise_id) REFERENCES entreprises(id) ON DELETE CASCADE
);

-- Insertion d'une entreprise et utilisateur de démo (sans mot de passe)
INSERT IGNORE INTO entreprises (nom, contact_gerant, telephone, ville, activite) 
VALUES ('Entreprise Demo', 'Admin Demo', '+237612345678', 'Yaoundé', 'Restauration');

INSERT IGNORE INTO utilisateurs (entreprise_id, telephone, nom, prenom, role) 
VALUES (1, '+237612345678', 'Admin', 'Demo', 'super_admin');