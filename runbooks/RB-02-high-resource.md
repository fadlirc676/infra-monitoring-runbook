# RB-02 — CPU / RAM tinggi

**Alert:** `HighCpu` (> 85% selama 10 menit), `HighMemory` (> 90% selama 10 menit) · **Severity:** warning (P3)

## Diagnosis
1. `top -o %CPU` atau `top -o %MEM`: proses apa yang paling berat?
2. Container: `docker stats --no-stream`.
3. Bandingkan dengan pola normal di Grafana (panel CPU/RAM 7 hari). Apakah ini lonjakan baru atau tren naik?
4. Lonjakan bersamaan dengan trafik web yang tidak wajar → curigai bot/DDoS, lanjut ke cek log akses (`goaccess`, `awk '{print $1}' access.log | sort | uniq -c | sort -nr | head`).

## Mitigasi
- Proses runaway → restart service terkait (bukan kill -9 database).
- Memory leak berulang → jadwalkan restart sementara dan buat tiket ke developer.
- Kapasitas memang kurang (tren naik berminggu-minggu) → ajukan upgrade lewat capacity planning, bukan dipadamkan setiap kali alert muncul.
