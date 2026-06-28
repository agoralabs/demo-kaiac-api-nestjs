# ── Build stage ───────────────────────────────────────────────────────────────
FROM 331816396577.dkr.ecr.us-west-2.amazonaws.com/node:24-alpine AS builder

WORKDIR /usr/src/app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# Purge des devDependencies pour l'image finale
RUN npm prune --production

# ── Runtime stage ─────────────────────────────────────────────────────────────
FROM 331816396577.dkr.ecr.us-west-2.amazonaws.com/node:24-alpine

# Installer AWS CLI (requis par l'entrypoint pour aws s3 cp)
RUN apk add --no-cache aws-cli

WORKDIR /usr/src/app

# Copier uniquement les artefacts du build stage
COPY --from=builder /usr/src/app/dist        ./dist
COPY --from=builder /usr/src/app/node_modules ./node_modules
COPY --from=builder /usr/src/app/package.json ./package.json

# Copier et rendre exécutable l'entrypoint
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["/entrypoint.sh"]
