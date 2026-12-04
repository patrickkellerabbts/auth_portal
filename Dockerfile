# ---------- Stage 1: Dependencies ----------
FROM node:24-alpine AS deps
WORKDIR /app

RUN npm install -g pnpm@10

# Nur Paketdateien kopieren: dieser Layer bleibt gecacht, solange sich die Dependencies nicht ändern
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

# ---------- Stage 2: Build ----------
FROM deps AS build

COPY . .

# Next.js schreibt NEXT_PUBLIC_* beim Build fest ins Browser-JavaScript,
# deshalb muss die Adresse hier bekannt sein und nicht erst beim Start
ARG NEXT_PUBLIC_API_URL
ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL
ENV NEXT_TELEMETRY_DISABLED=1
RUN test -n "$NEXT_PUBLIC_API_URL" || (echo "Build-Arg NEXT_PUBLIC_API_URL fehlt" && exit 1)
RUN pnpm build

# ---------- Stage 3: Runtime ----------
FROM node:24-alpine
WORKDIR /app

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV HOSTNAME=0.0.0.0
ENV PORT=3000

# Der Standalone-Output enthält nur die Dateien, die zur Laufzeit nötig sind
COPY --from=build --chown=node:node /app/.next/standalone ./
COPY --from=build --chown=node:node /app/.next/static ./.next/static
COPY --from=build --chown=node:node /app/public ./public

USER node
EXPOSE 3000

CMD ["node", "server.js"]
