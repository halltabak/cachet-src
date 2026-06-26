#!/bin/sh
# ==========================================================================
# Cachet-spezifischer Boot-Hook (serversideup führt /etc/entrypoint.d/*.sh
# beim Start aus). Publisht die Cachet-/Filament-Assets nach public/.
# Idempotent (--force). DB-Migrationen laufen via AUTORUN_LARAVEL_MIGRATION.
# ==========================================================================
set -e
cd /var/www/html

php artisan vendor:publish --tag=cachet --force || true
php artisan filament:assets || true
