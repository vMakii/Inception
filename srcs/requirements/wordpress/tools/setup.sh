#!/bin/bash

# Arrêter le script en cas d'erreur
set -e

# Attendre que MariaDB soit prêt
echo "Attente de MariaDB..."
until mysqladmin ping -h"mariadb" -P3306 -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent; do
    sleep 2
done

cd /var/www/html

# Télécharger WordPress si pas encore fait
if [ ! -f wp-config.php ]; then
    echo "Téléchargement de WordPress..."
    wp core download --allow-root
    
    echo "Configuration de WordPress..."
    wp config create --allow-root \
        --dbname=$MYSQL_DATABASE \
        --dbuser=$MYSQL_USER \
        --dbpass=$MYSQL_PASSWORD \
        --dbhost=mariadb:3306
fi

# Vérifier si WordPress est déjà installé
if ! wp core is-installed --allow-root 2>/dev/null; then
    echo "Installation de WordPress..."
    
    wp core install --allow-root \
        --url=https://$DOMAIN_NAME \
        --title="Inception 42" \
        --admin_user=$WP_ADMIN_USER \
        --admin_password=$WP_ADMIN_PASSWORD \
        --admin_email=$WP_ADMIN_EMAIL

    echo "Création de l'utilisateur WordPress..."
    wp user create $WP_USER $WP_USER_EMAIL \
        --user_pass=$WP_USER_PASSWORD \
        --role=author \
        --allow-root

    echo "WordPress est installé avec succès !"
else
    echo "WordPress est déjà installé."
fi

chown -R www-data:www-data /var/www/html

echo "Démarrage de PHP-FPM..."
# -F pour ne pas daemoniser et rester au premier plan
exec php-fpm8.2 -F