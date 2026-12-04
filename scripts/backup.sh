#!/usr/bin/env bash
# Backup harian: database + folder penting → arsip terkompresi + checksum + rotasi.
# Pola 3-2-1: salin hasil ke lokasi kedua (NAS/S3) lewat REMOTE_TARGET.
# Cron: 30 1 * * * /opt/ops/scripts/backup.sh >> /var/log/ops-backup.log 2>&1
set -Eeuo pipefail

BACKUP_DIR="${BACKUP_DIR:-/var/backups/ops}"
SOURCES="${SOURCES:-/etc /var/www}"
RETENTION_DAYS="${RETENTION_DAYS:-14}"
MYSQL_DB="${MYSQL_DB:-}"            # kosongkan bila tidak ada MySQL
REMOTE_TARGET="${REMOTE_TARGET:-}"  # contoh: backup@nas:/volume1/backups  atau  s3://bucket/ops
STAMP="$(date +%F_%H%M)"
HOST="$(hostname -s)"
OUT="$BACKUP_DIR/$HOST-$STAMP"

log() { printf '%s [%s] %s\n' "$(date '+%F %T')" "$1" "$2"; }
trap 'log ERROR "backup gagal di baris $LINENO"; exit 1' ERR

mkdir -p "$OUT"
log INFO "mulai backup ke $OUT"

# shellcheck disable=SC2086
tar --warning=no-file-changed -czf "$OUT/files.tar.gz" $SOURCES
if [[ -n "$MYSQL_DB" ]]; then
  mysqldump --single-transaction --quick --routines "$MYSQL_DB" | gzip > "$OUT/$MYSQL_DB.sql.gz"
fi
( cd "$OUT" && sha256sum ./* > SHA256SUMS )
log INFO "ukuran: $(du -sh "$OUT" | cut -f1)"

if [[ -n "$REMOTE_TARGET" ]]; then
  if [[ "$REMOTE_TARGET" == s3://* ]]; then aws s3 sync "$OUT" "$REMOTE_TARGET/$HOST-$STAMP"
  else rsync -a "$OUT" "$REMOTE_TARGET/"; fi
  log INFO "salinan off-site terkirim ke $REMOTE_TARGET"
fi

find "$BACKUP_DIR" -maxdepth 1 -type d -name "$HOST-*" -mtime +"$RETENTION_DAYS" -exec rm -rf {} +
log INFO "selesai; backup > $RETENTION_DAYS hari dihapus"
