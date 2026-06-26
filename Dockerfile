# ==========================================================================
# Cachet 3.x – Container-Image (Fork-Build)
# --------------------------------------------------------------------------
# Dieser Branch (`docker`) ist ein Fork von cachethq/cachet (3.x) und fügt
# nur die Container-/CI-Dateien hinzu. Das Image wird DIREKT aus dem hier
# eingecheckten Source gebaut -> update-fähig: Upstream 3.x in diesen Branch
# mergen, pushen, CI baut neu.
#
# Basis: serversideup/php (nginx + php-fpm + s6, Laravel-optimiert).
# Cachet 3.x = Laravel 11 + Filament + Livewire, benötigt PHP 8.4
# (composer.lock zieht Symfony 8.1 -> PHP >= 8.4.1).
# ==========================================================================
FROM serversideup/php:8.4-fpm-nginx AS build

USER root

# Zusätzliche PHP-Extensions (Postgres/MySQL + Filament/Cachet-Bedarf)
RUN install-php-extensions pdo_pgsql pdo_mysql intl bcmath gd zip exif pcntl

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# Source dieses Branches ins Image (= die Cachet-App selbst)
COPY . /var/www/html

# PHP-Dependencies (reproduzierbar via composer.lock).
# GitHub-Token als build-secret gegen API-Rate-Limits (in CI: GITHUB_TOKEN).
RUN --mount=type=secret,id=composer_github_token \
    sh -c 'if [ -f /run/secrets/composer_github_token ]; then \
             composer config -g github-oauth.github.com "$(cat /run/secrets/composer_github_token)"; \
           fi; \
           composer install --no-dev -o --no-interaction --no-progress'

# Eigene Boot-Hooks (Cachet-Assets publishen)
COPY .docker/entrypoint.d/ /etc/entrypoint.d/
RUN chmod +x /etc/entrypoint.d/*.sh \
 && chown -R www-data:www-data /var/www/html

USER www-data
