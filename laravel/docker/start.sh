#!/bin/sh
# Démarrage de l'API sur Render : migrations, données de démonstration, serveur.
set -e
cd /app

# Clé d'application générée au démarrage si elle n'est pas fournie
if [ -z "$APP_KEY" ]; then
  export APP_KEY="base64:$(php -r 'echo base64_encode(random_bytes(32));')"
fi

php artisan config:clear
php artisan migrate --force

# Comptes de démonstration créés uniquement si la base est vide
USERS=$(php artisan tinker --execute="echo \DB::table('users')->count();" | tail -n 1)
if [ "$USERS" = "0" ]; then
  php artisan db:seed --force
fi

exec php artisan serve --host=0.0.0.0 --port="${PORT:-8000}"
