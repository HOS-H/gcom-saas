FROM node:18-alpine

WORKDIR /app

# Installer les dépendances système nécessaires
RUN apk add --no-cache \
    curl \
    bash \
    git

# Copier les fichiers de package d'abord
COPY package*.json ./

# Installer les dépendances
RUN npm install

# Copier le code source
COPY . .

# Créer un utilisateur non-root pour la sécurité
#RUN addgroup -g 1001 -S nodejs && \
#    adduser -S nextjs -u 1001

# Changer les permissions
#RUN chown -R nextjs:nodejs /app
#USER nextjs

# Exposer le port
EXPOSE 5000

# Commande de démarrage
CMD ["npm", "run", "dev"]