#!/usr/bin/env bash
# A backup only counts if it can be restored: delete every volume and bring it all back.
set -euo pipefail
cd "$(dirname "$0")/.."
. tests/lib.sh

./lab up
set -a; . ./.env; set +a
dav() { curl -sS --fail-with-body --resolve "nextcloud.$LAB_DOMAIN:80:$LAB_IP" \
  -u "admin:$NEXTCLOUD_PASSWORD" "http://nextcloud.$LAB_DOMAIN/remote.php/dav/files/admin/$1" "${@:2}"; }

head -c 5000000 /dev/urandom > /tmp/before.bin
dav proof.bin -T /tmp/before.bin
docker compose exec -T -u www-data -e OC_PASS="$(openssl rand -hex 12)" nextcloud \
  php occ user:add --password-from-env colleague </dev/null
# Something made by hand in another service must come back too.
curl -sS --fail-with-body --resolve "grafana.$LAB_DOMAIN:80:$LAB_IP" -u "admin:$GRAFANA_PASSWORD" \
  -H 'Content-Type: application/json' -d '{"title":"Made by hand"}' "http://grafana.$LAB_DOMAIN/api/folders" >/dev/null

start=$SECONDS
./lab backup
pass "backup finished in $((SECONDS - start))s"

sudo test -s backups/config || fail "no repository in backups/"
if sudo grep -rqaF "$DB_PASSWORD" backups; then fail "the backup is readable without its password"; fi
pass "the backup holds no readable database password"

dav proof.bin -T /etc/hostname   # damage the file after the backup

docker compose --profile tools down --volumes
[ -z "$(docker volume ls -q --filter label=com.docker.compose.project=homelab)" ] || fail "volumes are left"
pass "every volume deleted"

start=$SECONDS
./lab restore --yes
took=$((SECONDS - start))

dav proof.bin -o /tmp/after.bin
cmp /tmp/before.bin /tmp/after.bin || fail "the file is different after the restore"
docker compose exec -T -u www-data nextcloud php occ user:info colleague </dev/null >/dev/null || fail "the user is gone"
curl -sS --resolve "grafana.$LAB_DOMAIN:80:$LAB_IP" -u "admin:$GRAFANA_PASSWORD" \
  "http://grafana.$LAB_DOMAIN/api/folders" | grep -q 'Made by hand' || fail "the Grafana folder is gone"
pass "file, user and settings are back, ${took}s after losing everything"

./lab backup
pass "and the next backup works"
