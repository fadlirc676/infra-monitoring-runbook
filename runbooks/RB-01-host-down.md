# RB-01 — Server tidak merespon (HostDown)

| | |
|---|---|
| **Alert** | `HostDown` (`up{job="node"} == 0` selama 2 menit) |
| **Severity** | critical → tiket **P1** bila server produksi |
| **Target respon** | 15 menit · target pulih 4 jam |

## Dampak
Semua layanan di server tersebut kemungkinan tidak bisa diakses.

## Diagnosis
1. Pastikan bukan masalah monitoring: `curl -s http://<ip>:9100/metrics | head`, lalu `ping <ip>`.
2. Ping gagal → cek konsol hypervisor/IPMI/iDRAC: apakah mati, hang, atau kernel panic?
3. Ping berhasil tapi exporter mati → `ssh <ip> 'systemctl status node_exporter'`. Ini bukan insiden layanan; turunkan ke P3.
4. Cek perubahan terakhir di log change management (deploy, patch, reboot terjadwal).

## Mitigasi
1. Hang → restart lewat konsol out-of-band. Catat jam restart di tiket.
2. Setelah naik: `./scripts/healthcheck.sh` dengan `SERVICES` dan `URLS` sesuai server.
3. Gagal boot → failover ke server cadangan sesuai DRP, atau restore dari backup terakhir (`verify-backup.sh` dulu).

## Eskalasi
Belum pulih dalam 30 menit → IT Manager. Butuh hardware → vendor sesuai kontrak support.

## Setelah pulih
Post-incident review maksimal 2 hari kerja: kronologi, akar masalah (5 Why), tindakan pencegahan.
