#!/bin/sh

set -e

if [ ! -f database/database.sqlite ]; then
    touch database/database.sqlite
    php artisan migrate --seed --force
else
    php artisan migrate --force
fi

php artisan storage:link
php artisan config:cache

php artisan serve --host=0.0.0.0 --port=${PORT:-10000}