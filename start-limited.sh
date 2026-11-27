#!/bin/bash
set -euo pipefail

config=${1:-/wp/config}
config=$(cd "$config" && pwd)
cpu=${LAB_CPUS:-0.60}
db_memory=${LAB_DB_MEMORY:-768m}
wp_memory=${LAB_WP_MEMORY:-512m}

docker run -d --name wp-db --network wp-net \
    --cpus "$cpu" --memory "$db_memory" \
    --mount type=bind,source=/wp/db_data,target=/var/lib/mysql \
    --mount "type=bind,source=$config/mysql-root.txt,target=/run/secrets/mysql-root,readonly" \
    --mount "type=bind,source=$config/mysql-user.txt,target=/run/secrets/mysql-user,readonly" \
    --env-file "$config/mysql.env" mysql:8.0

docker run -d --name wp-web --network wp-net -p 8080:80 \
    --cpus "$cpu" --memory "$wp_memory" \
    --mount type=bind,source=/wp/wp_data,target=/var/www/html/wp-content \
    --mount "type=bind,source=$config/mysql-user.txt,target=/run/secrets/mysql-user,readonly" \
    --env-file "$config/wordpress.env" wordpress:6.8-php8.3-apache
