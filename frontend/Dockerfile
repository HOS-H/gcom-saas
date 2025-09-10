FROM node:20-alpine

WORKDIR /app

# Installer les dépendances système
RUN apk add --no-cache \
    curl \
    bash

# Copier les fichiers de package d'abord
COPY package*.json ./

# Installer les dépendances
RUN npm install

# Copier le code source
COPY . .

# Exposer le port
EXPOSE 30

# Commande de démarrage
CMD ["npm", "run", "dev"]