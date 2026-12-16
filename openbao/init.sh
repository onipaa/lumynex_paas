#!/usr/bin/env bash
# init.sh — initialize and unseal the single OpenBao node, then enable the secret/ kv path.
#
# Usage:
#   init.sh
#
# Exit codes: 0 = success, 2 = usage/error
#
# Requires: bash, bao, jq, and BAO_ADDR of a running OpenBao.

set -euo pipefail

readonly PROG="$(basename "$0")"
readonly INIT_DIR="${OPENBAO_INIT_DIR:-/openbao/init}"
readonly INIT_JSON="${INIT_DIR}/init.json"
readonly ENV_FILE="${INIT_DIR}/openbao.env"

die() {
    echo "error: $*" >&2
    exit 2
}

command -v bao >/dev/null 2>&1 || die "bao not found"
command -v jq >/dev/null 2>&1 || die "jq not found"
[[ -n "${BAO_ADDR:-}" ]] || die "set BAO_ADDR"

mkdir -p "${INIT_DIR}"
chmod 700 "${INIT_DIR}"

wait_for_api() {
    local attempt status
    for attempt in $(seq 1 60); do
        set +e
        bao status >/dev/null 2>&1
        status=$?
        set -e
        if [[ "${status}" -eq 0 || "${status}" -eq 2 ]]; then
            return 0
        fi
        sleep 1
    done
    die "OpenBao did not answer at ${BAO_ADDR}"
}

status_field() {
    local field="$1"
    bao status -format=json 2>/dev/null | jq -r ".${field}" || true
}

wait_for_api

if [[ "$(status_field initialized)" != "true" ]]; then
    bao operator init -key-shares=1 -key-threshold=1 -format=json > "${INIT_JSON}"
    chmod 600 "${INIT_JSON}"
fi

[[ -f "${INIT_JSON}" ]] || die "missing ${INIT_JSON}"

unseal_key="$(jq -r '.unseal_keys_b64[0]' "${INIT_JSON}")"
root_token="$(jq -r '.root_token' "${INIT_JSON}")"
[[ -n "${unseal_key}" && "${unseal_key}" != "null" ]] || die "init json has no unseal key"
[[ -n "${root_token}" && "${root_token}" != "null" ]] || die "init json has no root token"

if [[ "$(status_field sealed)" == "true" ]]; then
    bao operator unseal "${unseal_key}" >/dev/null
fi

export BAO_TOKEN="${root_token}"
if ! bao secrets list -format=json | jq -e 'has("secret/")' >/dev/null; then
    bao secrets enable -path=secret kv-v2 >/dev/null
fi

umask 077
cat > "${ENV_FILE}" <<EOF
BAO_ADDR=${BAO_ADDR}
BAO_TOKEN=${root_token}
EOF
chmod 600 "${ENV_FILE}"
echo "OpenBao is unsealed and secret/ is a kv-v2 mount."
