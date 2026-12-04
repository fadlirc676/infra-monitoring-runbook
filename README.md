# Infra Monitoring & Incident Runbooks

![Docker](https://img.shields.io/badge/docker-compose-2496ED) ![Prometheus](https://img.shields.io/badge/Prometheus-E6522C) ![Grafana](https://img.shields.io/badge/Grafana-F46800) ![ITIL](https://img.shields.io/badge/process-ITIL%204-6f42c1)

Paket observability **siap pakai** untuk tim TI kantor atau UMKM: memantau server dan website, mengirim alert ke Telegram, lalu memandu teknisi lewat **runbook** saat insiden terjadi.

> Alat monitoring tanpa prosedur hanya menghasilkan notifikasi yang diabaikan. Karena itu setiap alert di repo ini punya tautan ke runbook-nya.

## Arsitektur

```
 node-exporter ─┐                       ┌─► Grafana (dashboard "IT Operations Overview")
 cAdvisor ──────┼──► Prometheus ──rules─┤
 blackbox ──────┘   (retensi 30 hari)   └─► Alertmanager ──► Telegram grup TI
 (HTTP + TLS probe)                                          (critical: ulang tiap 30 menit)
```

## Isi repo

| Path | Isi |
|---|---|
| `docker-compose.yml` | Prometheus, Alertmanager, Grafana, node-exporter, blackbox-exporter, cAdvisor |
| `prometheus/alerts.yml` | 8 aturan alert: host down, CPU, RAM, disk penuh, **prediksi disk penuh 24 jam**, website down/lambat, sertifikat TLS |
| `grafana/dashboards/` | Dashboard otomatis ter-provision: status server, uptime 30 hari, CPU/RAM/disk, latensi web, umur sertifikat |
| `scripts/backup.sh` | Backup file + MySQL, checksum SHA-256, salinan off-site (rsync/S3), rotasi |
| `scripts/verify-backup.sh` | **Uji restore** otomatis |
| `scripts/healthcheck.sh` | Cek cepat load, RAM, disk, service, URL saat insiden |
| `scripts/user-offboarding.sh` | Kunci akun karyawan keluar + jejak audit nomor tiket |
| `runbooks/` | RB-01 s/d RB-05 + template |

## Menjalankan

```bash
cp .env.example .env          # isi password Grafana
echo "<token-bot-telegram>" > alertmanager/telegram_token
docker compose up -d
# Grafana  → http://localhost:3000
# Prometheus → http://localhost:9090/alerts
```

Tambah server: pasang `node-exporter` di server tersebut, lalu tambahkan `IP:9100` ke `prometheus/prometheus.yml` dan jalankan `curl -X POST localhost:9090/-/reload`.

## Prinsip desain

- **Alert berbasis gejala dan prediksi.** `DiskWillFillIn24h` memakai `predict_linear` supaya tim bertindak sebelum disk benar-benar penuh.
- **Kurangi alert fatigue.** Ada durasi `for:`, alert dikelompokkan per instance, dan *inhibit rule* (kalau host down, warning CPU/RAM-nya disembunyikan).
- **Rahasia tidak di-commit.** Password lewat `.env`, token Telegram lewat file.
- **Backup 3-2-1 dan diuji.** Backup tanpa uji restore tidak bisa dijamin bisa dipakai.

## Pemetaan ke proses ITIL 4

| Praktik ITIL | Implementasi |
|---|---|
| Monitoring & Event Management | Prometheus rules + Alertmanager routing |
| Incident Management | Runbook RB-01–05, eskalasi, post-incident review |
| Service Continuity | `backup.sh` + `verify-backup.sh` |
| Information Security | Offboarding akun, pemantauan TLS |
| Capacity & Performance | Tren CPU/RAM/disk 30 hari |
