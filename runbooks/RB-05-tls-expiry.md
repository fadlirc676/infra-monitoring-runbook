# RB-05 — Sertifikat TLS akan habis

**Alert:** `TlsCertExpiringSoon` (< 14 hari) · **Severity:** warning, menjadi P1 bila < 2 hari

## Langkah
1. `echo | openssl s_client -connect <domain>:443 -servername <domain> 2>/dev/null | openssl x509 -noout -dates -issuer`
2. Let's Encrypt/certbot: `sudo certbot renew --dry-run`, lalu `sudo certbot renew` dan `systemctl reload nginx`.
3. Auto-renew gagal → cek `systemctl list-timers | grep certbot` dan log `/var/log/letsencrypt/`.
4. Sertifikat berbayar → ajukan perpanjangan ke vendor minimal 30 hari sebelumnya; masukkan tanggalnya ke kalender tim.
