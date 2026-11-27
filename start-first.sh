#!/bin/bash
set -euo pipefail

: "${MYSQL_ROOT_PASSWORD:?Задайте MYSQL_ROOT_PASSWORD}"
: "${MYSQL_PASSWORD:?Задайте MYSQL_PASSWORD}"
export MYSQL_ROOT_PASSWORD MYSQL_PASSWORD
export MYSQL_DATABASE=wordpress MYSQL_USER=wpuser
export WORDPRESS_DB_PASSWORD="$MYSQL_PASSWORD"

mkdir -p /wp/db_data /wp/wp_data
if ! docker network inspect wp-net >/dev/null 2>&1; then
    docker network create wp-net
fi

docker run -d --name wp-db --network wp-net \
    --mount type=bind,source=/wp/db_data,target=/var/lib/mysql \
    -e MYSQL_ROOT_PASSWORD -e MYSQL_DATABASE -e MYSQL_USER -e MYSQL_PASSWORD \
    mysql:8.0

docker run -d --name wp-web --network wp-net -p 8080:80 \
    --mount type=bind,source=/wp/wp_data,target=/var/www/html/wp-content \
    -e WORDPRESS_DB_HOST=wp-db:3306 -e WORDPRESS_DB_NAME=wordpress \
    -e WORDPRESS_DB_USER=wpuser -e WORDPRESS_DB_PASSWORD \
    wordpress:6.8-php8.3-apache
