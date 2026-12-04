# RB-03 — Disk hampir / akan penuh

**Alert:** `DiskAlmostFull` (> 90%, critical) · `DiskWillFillIn24h` (prediksi linear 6 jam, warning)

## Diagnosis
1. `df -h` → partisi mana.
2. `sudo du -xh --max-depth=2 / 2>/dev/null | sort -h | tail -20` → folder terbesar.
3. Tersangka umum: `/var/log` (log tidak dirotasi), `/var/lib/docker` (image/volume lama), folder backup lokal.

## Mitigasi (urut dari yang paling aman)
1. `sudo journalctl --vacuum-time=7d`
2. `docker system prune -f` (**jangan** pakai `--volumes` tanpa memastikan isinya)
3. Kompres/arsipkan log lama; pastikan `logrotate` aktif untuk aplikasi tersebut.
4. Pindahkan backup lama ke NAS/S3.
5. Belum cukup → perbesar disk (LVM/volume cloud) dan catat sebagai change.

**Jangan** menghapus file database atau file yang sedang ditulis proses (`lsof +L1` untuk mengecek file terhapus yang masih dipegang proses).
