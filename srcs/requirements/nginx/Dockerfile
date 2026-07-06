FROM debian:bookworm

# Installation des paquets nécessaires
RUN apt-get update && apt-get install -y \
    nginx \
    openssl \
    vim \
    curl \
    # Nettoyage des listes de paquets
    && rm -rf /var/lib/apt/lists/*

# Création des répertoires nécessaires
RUN mkdir -p /etc/ssl/certs /etc/ssl/private /run/nginx

# Génération du certificat SSL
RUN openssl req -x509 -nodes -sha256 -days 365 -newkey rsa:2048 \
    -out /etc/ssl/certs/nginx.crt \
    -keyout /etc/ssl/private/nginx.key \
    -subj "/C=FR/ST=IDF/L=Paris/O=42School/CN=mivogel.42.fr"

# Copie de la configuration
COPY conf/nginx.conf /etc/nginx/nginx.conf

# Exposition du port HTTPS
EXPOSE 443

# Lancement de nginx en premier plan
CMD ["nginx", "-g", "daemon off;"]