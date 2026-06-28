#!/bin/sh
set -e

ENV_FILE="/usr/src/app/.env"

# Télécharger le fichier .env depuis S3
if [ -n "$ENV_S3_PATH" ]; then
    echo "Downloading .env from S3: $ENV_S3_PATH"
    aws s3 cp "$ENV_S3_PATH" "$ENV_FILE"
    chmod 644 "$ENV_FILE"
    echo ".env downloaded successfully"
else
    echo "Warning: ENV_S3_PATH not set, starting without .env from S3"
fi

# Exporter les variables du .env dans l'environnement du process
# Cela permet à node de les lire via process.env sans @nestjs/config
if [ -f "$ENV_FILE" ]; then
    echo "Loading environment variables from $ENV_FILE"
    set -a
    . "$ENV_FILE"
    set +a
fi

# Démarrer l'application NestJS
# exec remplace le shell par node — les signaux (SIGTERM) arrivent directement à l'app
exec node dist/main
