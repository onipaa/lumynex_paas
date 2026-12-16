#!/usr/bin/env bash
# server.sh — give the OpenBao user its data directories, then start one server.
#
# Usage:
#   server.sh
#
# Exit codes: 0 = server exited cleanly, 2 = usage/error
#
# Requires: bash, bao, and su-exec. Run as root so the volume can be chowned.

set -euo pipefail

readonly PROG="$(basename "$0")"

die() {
    echo "error: $*" >&2
    exit 2
}

command -v bao >/dev/null 2>&1 || die "bao not found"
command -v su-exec >/dev/null 2>&1 || die "su-exec not found"
[[ "$(id -u)" -eq 0 ]] || die "run as root"

mkdir -p /openbao/data /openbao/audit
chown -R openbao:openbao /openbao/data /openbao/audit
exec su-exec openbao bao server -config=/openbao/config/openbao.hcl
