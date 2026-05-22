#!/bin/sh
set -e

echo "[entrypoint] Running database migrations..."
php bin/console doctrine:migrations:migrate --no-interaction

echo "[entrypoint] Starting PHP-FPM..."
exec php-fpm
