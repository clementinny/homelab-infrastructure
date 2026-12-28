#!/usr/bin/env bash
# Starts the lab on a clean machine, then breaks a service on purpose.
set -euo pipefail
cd "$(dirname "$0")/.."
. tests/lib.sh

start=$SECONDS
./lab up
pass "from nothing to every service answering in $((SECONDS - start))s, images included"
set -a; . ./.env; set +a

[ "$(dig +short @"$LAB_IP" "nextcloud.$LAB_DOMAIN")" = "$LAB_IP" ] || fail "lab names do not resolve"
[ "$(dig +short @"$LAB_IP" doubleclick.net)" = 0.0.0.0 ] || fail "the ad server is not blocked"
[ -n "$(dig +short @"$LAB_IP" example.com)" ] || fail "normal names do not resolve"
pass "DNS: lab names resolve, an ad server is blocked, normal sites work"

if docker compose logs npm 2>&1 | grep -qF "$NPM_PASSWORD"; then fail "a password is in the logs"; fi
pass "the proxy password is not in the logs"

docker compose exec -T prometheus wget -q -T 5 -O /dev/null http://blackbox:9115/ </dev/null ||
  fail "Prometheus cannot reach the blackbox exporter"
if docker compose exec -T prometheus wget -q -T 5 -O /dev/null http://1.1.1.1 </dev/null 2>/dev/null; then
  fail "the metrics network can reach the internet"
fi
pass "the metrics network has no route to the internet"

again=$(./lab up)
if grep -q Routing <<<"$again"; then fail "a second ./lab up changed the proxy"; fi
pass "running ./lab up twice changes nothing"

export COMPOSE_FILE=compose.yaml:tests/compose.test.yaml
docker compose up -d discord-mock
echo http://discord-mock:8080/webhook | ./lab alerts

got() { docker compose logs discord-mock | grep DISCORD | grep -F "$1" | grep -qF jellyfin; }
docker compose stop jellyfin
wait_for 240 "stopping Jellyfin sends a Discord alert" got ServiceDown
docker compose start jellyfin
wait_for 240 "starting it again sends the all-clear" got fixed
