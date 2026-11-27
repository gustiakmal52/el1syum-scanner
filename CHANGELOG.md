# Changelog

## 1.0.0

- Rilis awal repo `el1syum-scanner`.
- Pipeline 8 fase: toolchain check, passive enum, resolve/probe, port scan, URL harvest, fuzz, nuclei, exploit+validasi, report.
- fallback `curl`/`python3` untuk tool yang tidak terpasang.
- `exploit/differential.json` untuk evidence baseline → payload → response change.
- `report/summary.md` + `report/coverage.md` dengan closure discipline.
- Opsi baru: `-v/--version`, `--no-port`, `--no-passive`, `--no-wayback` untuk demo lokal/offline.
- Perbaikan: argumen OTX sekarang menerima domain; endpoint JS hasil ekstrak kini masuk ke `enum/urls.txt`; fallback port scan membuat `recon/hosts.txt` lebih dulu.
- `install.sh` + dokumentasi instalasi, pemakaian, troubleshooting, screenshot hasil run nyata.
