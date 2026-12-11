# syntax=docker/dockerfile:1

FROM php:8.4.28-apache-bookworm AS php-base

ENV APP_ENV=production \
    APP_DEBUG=false \
    LOG_CHANNEL=stderr \
    LOG_LEVEL=error

WORKDIR /var/www/html

RUN apt-get update \
    && apt-get install -y --no-install-recommends libonig-dev libzip-dev unzip \
    && docker-php-ext-install -j"$(nproc)" pdo_mysql mbstring zip opcache \
    && a2enmod rewrite \
    && sed -i 's/^Listen 80$/Listen 34110/' /etc/apache2/ports.conf \
    && cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" \
    && rm -rf /var/lib/apt/lists/*

COPY docker/apache.conf /etc/apache2/sites-available/000-default.conf
COPY docker/php.ini /usr/local/etc/php/conf.d/99-app.ini

FROM php-base AS dependencies

ENV COMPOSER_ALLOW_SUPERUSER=1
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# Install locked production dependencies without needing a database or secrets.
COPY composer.json composer.lock ./
RUN composer install --no-dev --prefer-dist --no-interaction --no-progress \
    --no-scripts --no-autoloader

COPY . .
RUN composer dump-autoload --no-dev --optimize --no-interaction \
    && composer check-platform-reqs --no-dev

FROM php-base AS production

COPY --from=dependencies /var/www/html /var/www/html
COPY docker/entrypoint.sh /usr/local/bin/app-entrypoint

# Keep an independent copy: an empty persistent mount can hide bundled assets.
RUN mkdir -p /opt/app-public \
    && cp -a storage/app/public/. /opt/app-public/ \
    && ln -s /var/www/html/storage/app/public public/storage \
    && chmod 755 /var/www/html /usr/local/bin/app-entrypoint \
    && chown -R www-data:www-data storage bootstrap/cache

EXPOSE 34110

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD curl --fail --silent --show-error http://127.0.0.1:34110/up || exit 1

ENTRYPOINT ["app-entrypoint"]
CMD ["apache2-foreground"]
