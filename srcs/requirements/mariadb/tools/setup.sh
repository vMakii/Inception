#!/bin/bash

set -e

echo "Configuration de MariaDB..."

if [ -z "$MYSQL_ROOT_PASSWORD" ]; then
    echo "Erreur: MYSQL_ROOT_PASSWORD n'est pas defini."
    exit 1
fi

# Creer les repertoires necessaires
# mkdir -p /var/log/mysql
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Verifier si la base de donnees est deja initialisee
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    echo "Initialisation de la base de donnees..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql --skip-test-db > /dev/null

    # Temp pour config
    mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking &
    pid=$!

    # Attendre que MariaDB soit pret
    echo "Attente du demarrage de MariaDB..."
    until mysqladmin ping --silent; do
        sleep 1
    done

    echo "MariaDB est pret. Configuration de la base de donnees..."

    # config SQL
    mysql -u root <<EOSQL
        FLUSH PRIVILEGES;
        DELETE FROM mysql.user WHERE User='';
        DROP DATABASE IF EXISTS test;
        CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
        CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
        GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
        ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
        FLUSH PRIVILEGES;
EOSQL

    # arret propre du serveur temporaire
    mysqladmin -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown
    wait "$pid"
fi

echo "Demarrage normal de MariaDB..."
exec mysqld --user=mysql --console --skip-networking=0 --bind-address=0.0.0.0
