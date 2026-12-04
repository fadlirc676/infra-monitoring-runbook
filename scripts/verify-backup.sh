#!/usr/bin/env bash
# Uji restore: backup yang tidak pernah diuji = tidak ada backup.
# Memverifikasi checksum dan mengekstrak ke folder sementara.
set -Eeuo pipefail
LATEST="$(ls -1dt "${BACKUP_DIR:-/var/backups/ops}"/*/ | head -1)"
echo "Memeriksa $LATEST"
( cd "$LATEST" && sha256sum -c SHA256SUMS )
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
tar -xzf "$LATEST/files.tar.gz" -C "$TMP"
echo "OK: $(find "$TMP" -type f | wc -l) file berhasil dipulihkan ke $TMP"
