#!/usr/bin/env bash
# Offboarding akun Linux karyawan: kunci, cabut SSH key, arsipkan home, catat audit.
# Pemakaian: sudo ./user-offboarding.sh <username> <nomor-tiket>
set -Eeuo pipefail
USER_NAME="${1:?username wajib}"; TICKET="${2:?nomor tiket wajib (jejak audit)}"
ARCHIVE_DIR=/var/archive/offboarded; AUDIT=/var/log/ops-offboarding.log
id "$USER_NAME" &>/dev/null || { echo "user $USER_NAME tidak ada"; exit 1; }

usermod --lock --expiredate 1 "$USER_NAME"
pkill -KILL -u "$USER_NAME" || true
HOME_DIR=$(getent passwd "$USER_NAME" | cut -d: -f6)
[[ -f "$HOME_DIR/.ssh/authorized_keys" ]] && mv "$HOME_DIR/.ssh/authorized_keys" "$HOME_DIR/.ssh/authorized_keys.revoked"
crontab -r -u "$USER_NAME" 2>/dev/null || true
mkdir -p "$ARCHIVE_DIR"
tar -czf "$ARCHIVE_DIR/$USER_NAME-$(date +%F).tar.gz" -C "$(dirname "$HOME_DIR")" "$(basename "$HOME_DIR")"
echo "$(date -Is) offboard user=$USER_NAME ticket=$TICKET by=${SUDO_USER:-root}" >> "$AUDIT"
echo "Selesai. Akun $USER_NAME dikunci; arsip home di $ARCHIVE_DIR. Hapus permanen setelah masa retensi sesuai kebijakan."
