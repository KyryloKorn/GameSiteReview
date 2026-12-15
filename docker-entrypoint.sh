#!/bin/sh
set -e

echo "=== GameSiteReview Container Initializing ==="

# Wait for database if DATABASE_URL is set
if [ -n "$DATABASE_URL" ]; then
  echo "[entrypoint] Checking database availability..."
  MAX_RETRIES=30
  COUNT=0
  until node -e "
    const { Client } = require('pg');
    const client = new Client({ connectionString: process.env.DATABASE_URL, connectionTimeoutMillis: 2000 });
    client.connect()
      .then(() => { client.end(); process.exit(0); })
      .catch(() => process.exit(1));
  " 2>/dev/null; do
    COUNT=$((COUNT + 1))
    if [ $COUNT -ge $MAX_RETRIES ]; then
      echo "[entrypoint] Warning: Database connection timed out after $MAX_RETRIES attempts. Proceeding anyway..."
      break
    fi
    echo "[entrypoint] Database not ready yet (attempt $COUNT/$MAX_RETRIES)... waiting 2s"
    sleep 2
  done

  if [ $COUNT -lt $MAX_RETRIES ]; then
    echo "[entrypoint] Database is ready!"
    if [ "$AUTO_MIGRATE" != "false" ]; then
      echo "[entrypoint] Running database schema sync/migrations..."
      npx prisma migrate deploy || npx prisma db push || echo "[entrypoint] Migration skipped or encountered non-fatal error."
    fi
  fi
fi

echo "[entrypoint] Launching application process..."
exec "$@"
