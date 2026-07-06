FROM debian:bookworm

# Installation des paquets necessaires
RUN apt-get update && apt-get install -y \
    mariadb-server \
    mariadb-client \
    vim \
    curl \
    && rm -rf /var/lib/apt/lists/*

# dossier pour le socket de MariaDB
RUN mkdir -p /run/mysqld && chown -R mysql:mysql /run/mysqld

# Copie du fichier de configuration MariaDB
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Copie du script de configuration
COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

# Exposition du port par defaut de MariaDB
EXPOSE 3306

# Commande d'entree au demarrage du conteneur
ENTRYPOINT [ "/setup.sh" ]