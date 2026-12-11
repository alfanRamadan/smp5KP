#!/bin/sh
set -eu

cd /var/www/html

if [ "${1:-}" = "apache2-foreground" ]; then
    if [ -z "${APP_KEY:-}" ]; then
        echo >&2 'APP_KEY wajib diisi melalui Environment Variables di Coolify.'
        exit 1
    fi

    mkdir -p storage/app/public storage/app/private \
        storage/framework/cache/data storage/framework/cache/locks \
        storage/framework/sessions storage/framework/views storage/logs bootstrap/cache

    # Initialize once per volume, preserving existing uploads and later deletions.
    if [ ! -f storage/.public-assets-initialized ]; then
        cp -an /opt/app-public/. storage/app/public/
        touch storage/.public-assets-initialized
    fi

    chown -R www-data:www-data storage bootstrap/cache

    # Rebuild with runtime environment variables, never build-time credentials.
    su -s /bin/sh www-data -c 'php artisan config:clear'

    if [ "${RUN_MIGRATIONS:-false}" = "true" ]; then
        su -s /bin/sh www-data -c 'php artisan migrate --force --no-interaction'
    fi

    su -s /bin/sh www-data -c 'php artisan config:cache'
    su -s /bin/sh www-data -c 'php artisan route:cache'
    su -s /bin/sh www-data -c 'php artisan view:cache'
fi

exec docker-php-entrypoint "$@"
