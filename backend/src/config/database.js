const { Sequelize } = require('sequelize');
require('dotenv').config();

// Configuration sans mot de passe
const sequelize = new Sequelize(
  process.env.DB_NAME,
  process.env.DB_USER,
  process.env.DB_PASSWORD || null, // Gérer le mot de passe vide
  {
    host: process.env.DB_HOST,
    dialect: 'mysql',
    logging: process.env.NODE_ENV === 'development' ? console.log : false,
    pool: {
      max: 10,
      min: 0,
      acquire: 30000,
      idle: 10000
    },
    dialectOptions: {
      // Options supplémentaires pour connexion sans mot de passe
      connectTimeout: 60000
    }
  }
);

module.exports = sequelize;