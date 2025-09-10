-- Script d'initialisation de la base de données Gcom
CREATE DATABASE IF NOT EXISTS gcom_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE gcom_db;

-- Table des entreprises (multi-tenant core)
CREATE TABLE IF NOT EXISTS entreprises (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(255) NOT NULL,
    contact_gerant VARCHAR(255) NOT NULL UNIQUE,
    telephone VARCHAR(50),
    adresse TEXT,
    ville VARCHAR(100),
    pays VARCHAR(100) DEFAULT 'CM',
    devise VARCHAR(10) DEFAULT 'XAF',
    fuseau_horaire VARCHAR(50) DEFAULT 'Africa/Douala',
    activite VARCHAR(255),
    plan VARCHAR(50) DEFAULT 'starter',
    actif BOOLEAN DEFAULT true,
    modules_actives JSON DEFAULT '{
        "restaurant": true,
        "billard": true,
        "bar": true,
        "stock": true,
        "caisse": true
    }',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des utilisateurs
CREATE TABLE IF NOT EXISTS utilisateurs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    entreprise_id INT NOT NULL,
    telephone VARCHAR(50) NOT NULL UNIQUE,
    mot_de_passe VARCHAR(255) NOT NULL,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    role ENUM('super_admin', 'admin_entreprise', 'manager', 'caissier', 'stockiste', 'serveur', 'comptable') DEFAULT 'caissier',
    actif BOOLEAN DEFAULT true,
    dernier_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (entreprise_id) REFERENCES entreprises(id) ON DELETE CASCADE
) ENGINE=InnoDB CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Index pour les performances
CREATE INDEX idx_utilisateurs_entreprise ON utilisateurs(entreprise_id);
CREATE INDEX idx_utilisateurs_telephone ON utilisateurs(telephone);
CREATE INDEX idx_utilisateurs_role ON utilisateurs(role);

-- Insertion des données de test
INSERT INTO entreprises (nom, contact_gerant, telephone, ville, activite) VALUES
('Entreprise Demo', '+237699999999', '+237677777777', 'Yaoundé', 'Restaurant-Bar'),
('SuperMart', '+237688888888', '+237666666666', 'Douala', 'Supermarché');

INSERT INTO utilisateurs (entreprise_id, telephone, mot_de_passe, nom, prenom, role) VALUES
(1, '+237677777777', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Admin', 'Gcom', 'admin_entreprise'),
(2, '+237666666666', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Manager', 'SuperMart', 'manager');

-- Création de l'utilisateur MySQL pour l'application
CREATE USER IF NOT EXISTS 'gcomuser'@'%' IDENTIFIED BY 'gcompassword';
GRANT ALL PRIVILEGES ON gcom.* TO 'gcomuser'@'%';
FLUSH PRIVILEGES;