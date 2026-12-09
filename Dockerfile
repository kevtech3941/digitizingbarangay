# Container image for Vercel (Container Runtime) or any Docker host.
#
#   docker build -t barangay .
#   docker run -p 8080:80 --env-file .env.vercel barangay
#
# Apache + PHP 8.2 so the existing .htaccess rules (routing, blocked folders, headers) apply
# unchanged. The disk inside the container is temporary, so DEPLOY_TARGET=vercel switches the
# application to database sessions and Vercel Blob uploads (see docs/DEPLOY-VERCEL.md).

# ---- Composer packages (spatie/image-optimizer) -----------------------------------------------
FROM composer:2 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-interaction --no-progress --no-scripts \
        --optimize-autoloader --ignore-platform-reqs

# ---- Application -----------------------------------------------------------------------------
FROM php:8.2-apache

# PHP's MySQL driver; the photo compression programs; certificates for TLS to hosted MySQL.
RUN apt-get update \
 && apt-get install -y --no-install-recommends jpegoptim pngquant optipng gifsicle webp ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && docker-php-ext-install pdo_mysql \
 && a2enmod rewrite headers remoteip

COPY docker/php.ini /usr/local/etc/php/conf.d/zz-app.ini
COPY docker/apache.conf /etc/apache2/conf-available/zz-app.conf

# Vercel sends traffic to the port in $PORT (80 unless changed in the project settings).
RUN a2enconf zz-app \
 && sed -i 's/^Listen 80$/Listen ${PORT}/' /etc/apache2/ports.conf \
 && sed -i 's/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/' /etc/apache2/sites-available/000-default.conf

ENV PORT=80 \
    DEPLOY_TARGET=vercel \
    APP_ENV=production \
    APP_DEBUG=false \
    DB_SSL_CA=/etc/ssl/certs/ca-certificates.crt

WORKDIR /var/www/html
COPY --chown=www-data:www-data . .
COPY --from=vendor --chown=www-data:www-data /app/vendor ./vendor

RUN php scripts/build_assets.php \
 && mkdir -p storage/logs storage/cache storage/audit storage/backups uploads \
 && chown -R www-data:www-data storage uploads assets

EXPOSE 80
