# RB-04 — Website tidak bisa diakses / lambat

**Alert:** `WebsiteDown` (probe gagal 3 menit, critical), `SlowWebsite` (> 3 detik, warning)

## Diagnosis
1. Cek dari luar jaringan kantor (HP dengan data seluler) untuk memastikan masalahnya bukan di sisi kita.
2. `curl -sv https://<domain> -o /dev/null` → DNS? TLS? HTTP status?
3. DNS: `dig +short <domain>` sesuai dengan IP server/hosting?
4. Hosting statis (GitHub Pages/Vercel) → cek status page provider.
5. Server sendiri → `systemctl status nginx`, `tail -50 /var/log/nginx/error.log`, lalu cek apakah backend/DB hidup.

## Mitigasi
- nginx mati → `nginx -t && systemctl restart nginx`.
- Deploy terakhir bermasalah → rollback ke versi sebelumnya (catat di tiket).
- Serangan trafik → aktifkan rate limiting / mode "under attack" di CDN/WAF.
- Informasikan status ke pengguna bisnis bila down > 15 menit.
