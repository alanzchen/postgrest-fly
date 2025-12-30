#!/bin/sh
set -eu

# Require JWT auth (no anonymous access).
: "${PGRST_DB_URI:?Set PGRST_DB_URI (libpq connection string)}"
: "${PGRST_DB_SCHEMAS:?Set PGRST_DB_SCHEMAS (e.g. public)}"
: "${PGRST_JWT_SECRET:?Set PGRST_JWT_SECRET (must be >= 32 chars)}"

# Enforce: do NOT allow anonymous requests.
# When db-anon-role is unset, anonymous access is blocked.
if [ -n "${PGRST_DB_ANON_ROLE:-}" ]; then
  echo "Refusing to start: PGRST_DB_ANON_ROLE must be unset (auth required for all requests)."
  exit 1
fi

# Ensure it listens on all interfaces inside the container
export PGRST_SERVER_HOST="${PGRST_SERVER_HOST:-::}"
export PGRST_SERVER_PORT="${PGRST_SERVER_PORT:-3000}"
export PGRST_ADMIN_SERVER_PORT="${PGRST_ADMIN_SERVER_PORT:-3001}"

exec postgrest
