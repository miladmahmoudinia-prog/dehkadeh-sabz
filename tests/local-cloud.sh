#!/usr/bin/env bash
# Isolated test services only. Never points the game at hosted Supabase.
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
dbpw=$(openssl rand -hex 21)
jwt=$(openssl rand -hex 32)
docker network create "gj-net-$$" >/dev/null
cleanup() {
  docker stop gj-auth-$$ gj-rest-$$ gj-pg-$$ >/dev/null 2>&1 || true
  docker network rm "gj-net-$$" >/dev/null
}
trap cleanup EXIT
docker run --rm -d --name gj-pg-$$ --network "gj-net-$$" -e POSTGRES_PASSWORD="$dbpw" postgres:17-alpine >/dev/null
for i in {1..60}; do docker exec gj-pg-$$ pg_isready -h 127.0.0.1 -U postgres >/dev/null && break; sleep 1;done
docker exec -i gj-pg-$$ psql -U postgres -v ON_ERROR_STOP=1 <<SQL
create role anon nologin;
create role authenticated nologin;
create role service_role nologin;
create role authenticator noinherit login password '$dbpw';
grant anon, authenticated to authenticator;
create role supabase_auth_admin login password '$dbpw' createrole;
create schema auth authorization supabase_auth_admin;
alter role supabase_auth_admin set search_path=auth, public;
create extension if not exists pgcrypto;
SQL
docker run -d --rm --name gj-auth-$$ --network "gj-net-$$" -p 127.0.0.1:55391:9999  -e GOTRUE_API_HOST=0.0.0.0 -e GOTRUE_API_PORT=9999 -e API_EXTERNAL_URL=http://127.0.0.1:55393/auth/v1  -e GOTRUE_DB_DRIVER=postgres -e GOTRUE_DB_DATABASE_URL="postgres://supabase_auth_admin:$dbpw@gj-pg-$$:5432/postgres?sslmode=disable"  -e GOTRUE_SITE_URL=http://127.0.0.1:55393 -e GOTRUE_JWT_SECRET="$jwt" -e GOTRUE_JWT_AUD=authenticated -e GOTRUE_JWT_DEFAULT_GROUP_NAME=authenticated  -e GOTRUE_EXTERNAL_EMAIL_ENABLED=true -e GOTRUE_MAILER_AUTOCONFIRM=true supabase/gotrue:v2.180.0 >/dev/null
docker run -d --rm --name gj-rest-$$ --network "gj-net-$$" -p 127.0.0.1:55392:3000  -e PGRST_DB_URI="postgres://authenticator:$dbpw@gj-pg-$$:5432/postgres" -e PGRST_DB_SCHEMAS=public -e PGRST_DB_ANON_ROLE=anon -e PGRST_JWT_SECRET="$jwt" postgrest/postgrest:v12.2.12 >/dev/null
curl -fsS --retry 30 --retry-all-errors --retry-delay 1 http://127.0.0.1:55391/health
docker exec -i gj-pg-$$ psql -U postgres -v ON_ERROR_STOP=1 <supabase/migrations/202612140001_villages.sql
curl -fsS --retry 30 --retry-all-errors --retry-delay 1 http://127.0.0.1:55392/ >/dev/null
python3 tests/cloud.py
