# EL1SYUM SCANNER

```
   ███████╗██╗     ██╗    ███████╗██╗   ██╗███╗   ███╗██╗██╗   ██╗
   ██╔════╝██║     ██║    ██╔════╝██║   ██║████╗ ████║██║██║   ██║
   █████╗  ██║     ██║    ███████╗██║   ██║██╔████╔██║██║██║   ██║
   ██╔══╝  ██║     ██║    ╚════██║██║   ██║██║╚██╔╝██║██║██║   ██║
   ███████╗███████╗███████╗███████║╚██████╔╝██║ ╚═╝ ██║██║╚██████╔╝
   ╚══════╝╚══════╝╚══════╝╚══════╝ ╚═════╝ ╚═╝     ╚═╝╚═╝ ╚═════╝
        D E E P   R E C O N   →   E X P L O I T   P I P E L I N E
```

`el1syum.sh` adalah pipeline recon + endpoint mining + validasi exploit satu perintah, satu file, evidence-first. Semua hasil ditulis ke `evidence-<target>/` dengan struktur `recon/`, `enum/`, `exploit/`, `report/`. Tool eksternal bersifat opsional: yang tidak ada otomatis diganti fallback `curl`/`python3`.

**Versi:** 1.0.0 · **Bahasa:** Bash + Python3 · **Lisensi:** MIT

---

## Fitur

| # | Fase | Yang dilakukan | Tool dipakai (fallback bila missing) |
|---|------|----------------|--------------------------------------|
| 0 | Toolchain check | Deteksi 25+ tool, hitung aktif/missing | `command -v` |
| 1 | Passive enum | Subdomain dari subfinder, amass, assetfinder, findomain, crt.sh, CertSpotter, AlienVault OTX | curl + python3 |
| 2 | Resolve + probe | Resolusi DNS, HTTP probe, status code, title, tech fingerprint, IP | dnsx/httpx → curl |
| 3 | Port scan | Top-1000 port via naabu; fallback 12 port umum via curl | naabu → curl |
| 4 | URL harvest | Wayback CDX, gau, katana, hakrawler, gospider, ekstrak endpoint dari file JS | curl + python3 |
| 5 | Fuzz endpoint | Parameter harvest + directory brute; wordlist bawaan (swagger, graphql, actuator, .env, dll) | ffuf, feroxbuster, arjun, paramspider |
| 6 | Nuclei scan | Deteksi low/medium/high/critical | nuclei |
| 7 | Exploit + validasi | sqlmap batch; nuclei CVE/exposure/exploit; differential validator (SQLi, error oracle, IDOR, hidden param); SSRF internal probe; JWT decode + `alg=none` presence; dalfox XSS | sqlmap, nuclei, dalfox, python3 |
| 8 | Report | `summary.md` (statistik + closure discipline) dan `coverage.md` (checklist cakupan) | shell |

### Prinsip evidence-first

- Setiap kandidat harus punya pasangan **baseline → payload → response change → effect**, ditulis ke `exploit/differential.json`.
- Kandidat differential diberi status `open_proof_gap`, bukan langsung `confirmed`.
- Finding nuclei/sqlmap ditandai butuh triage false positive.
- `report/coverage.md` menyisakan checkbox verifikasi manual yang belum dilakukan.

---

## Instalasi

### Opsi 1 — clone + installer (direkomendasikan)

```bash
git clone https://github.com/gustiakmal52/el1syum-scanner.git
cd el1syum-scanner
bash install.sh
```

Installer menaruh `el1syum` dan symlink `el1syum.sh` ke `~/.local/bin`. Bila direktori itu belum ada di `PATH`:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Verifikasi:

```bash
el1syum --version
# el1syum 1.0.0
```

### Opsi 2 — manual, tanpa install

```bash
git clone https://github.com/gustiakmal52/el1syum-scanner.git
cd el1syum-scanner
chmod +x el1syum.sh
./el1syum.sh --help
```

### Dependency

Wajib:

```bash
bash curl python3
```

Debian / Ubuntu / Kali:

```bash
sudo apt update
sudo apt install -y bash curl python3
```

Arch / BlackArch:

```bash
sudo pacman -S bash curl python
```

Termux:

```bash
pkg install bash curl python
```

Tool opsional (semua punya fallback, install sesuai kebutuhan):

```bash
subfinder amass assetfinder findomain dnsx httpx naabu katana gau waybackurls \
hakrawler gospider ffuf feroxbuster dirsearch arjun paramspider nuclei sqlmap dalfox jq massdns
```

Contoh pemasangan cepat di Kali:

```bash
sudo apt install -y ffuf feroxbuster dirsearch sqlmap jq
go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install github.com/projectdiscovery/httpx/cmd/httpx@latest
go install github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
```

---

## Cara pakai

```text
PEMAKAIAN:
  ./el1syum.sh target.com                  # full pipeline (recon → exploit → report)
  ./el1syum.sh https://target.com/path     # mulai dari URL
  ./el1syum.sh target.com --recon-only     # tanpa exploit
  ./el1syum.sh target.com --fast           # agresif (rate 120)
  ./el1syum.sh -f targets.txt              # banyak target, loop

OPSI:
  -f FILE          daftar target (1 baris = 1 domain/URL)
  --recon-only     hentikan sebelum fase exploit
  --exploit-only   pakai hasil evidence yang sudah ada
  --no-nuclei      skip nuclei
  --no-dir         skip directory/parameter fuzz
  --no-port        skip port scan (cepat / target lokal)
  --no-passive     skip crt.sh/certspotter/otx + subfinder/amass (offline)
  --no-wayback     skip Wayback CDX / gau / waybackurls (offline)
  --threads N      default 40
  --rate N         req/detik (default 25, --fast = 120)
  --wl FILE        wordlist kustom untuk ffuf
  --out DIR        default evidence-<target>
  -v, --version    tampilkan versi
  -h, --help       bantuan
```

### Contoh

Recon saja, aman untuk baseline awal:

```bash
el1syum example.com --recon-only --no-nuclei --no-dir --out evidence-example
```

Demo lokal cepat (port scan + wayback dilewati, selesai ~38 detik):

```bash
./el1syum.sh http://127.0.0.1:8000 \
  --recon-only --no-nuclei --no-dir \
  --no-port --no-wayback \
  --rate 10 --threads 10 --out evidence-demo
```

Demo benar-benar offline tambahkan `--no-passive`.

Full pipeline dengan rate kalem:

```bash
el1syum https://target.com/app --rate 15 --threads 20 --out evidence-target
```

Mode agresif pada target yang sudah diizinkan:

```bash
el1syum target.com --fast
```

Batch banyak target:

```bash
cat targets.txt
# example.com
# test.example.org
# https://lab.internal/app

el1syum -f targets.txt --recon-only
```

Lanjut eksploitasi dari evidence yang sudah ada (tanpa mengulang recon):

```bash
el1syum example.com --exploit-only --out evidence-example
```

Wordlist kustom untuk ffuf:

```bash
el1syum target.com --wl /usr/share/wordlists/dirb/common.txt
```

---

## Struktur output

```text
evidence-<target>/
├── recon/
│   ├── subs.txt            # semua subdomain unik
│   ├── crt.json            # hasil crt.sh
│   ├── certspotter.json
│   ├── otx.json
│   ├── resolved.txt
│   ├── live.txt            # host yang merespons
│   ├── hosts.txt
│   ├── ports.txt
│   ├── naabu.txt
│   └── httpx.txt           # status, title, tech, server, IP
├── enum/
│   ├── urls.txt            # URL harvest + endpoint JS
│   ├── jsurls.txt
│   ├── js_endpoints.txt
│   ├── params.txt
│   ├── wordlist.txt
│   ├── ffuf.json / ffuf_hits.txt
│   ├── ferox.txt
│   ├── nuclei.txt
│   └── gospider/, gau.txt, katana.txt
├── exploit/
│   ├── param_urls.txt
│   ├── differential.json   # evidence kandidat (baseline vs payload)
│   ├── differential.txt
│   ├── sqlmap_run.log
│   ├── ssrf/hits.txt
│   ├── jwt/tokens.txt, jwt/decoded.txt
│   ├── nuclei_exploit/hits.txt
│   └── param/xss.txt
└── report/
    ├── summary.md
    └── coverage.md
```

---

## Screenshot (hasil eksekusi nyata)

Help / banner:

![Help dan banner](screenshots/01-help.png)

Proses recon langsung (toolchain check sampai laporan):

![Run recon](screenshots/02-recon-run.png)

Ringkasan laporan:

![Summary report](screenshots/03-report.png)

Coverage checklist:

![Coverage](screenshots/04-coverage.png)

Artefak enumerasi:

![Enum artefak](screenshots/05-enum-artefak.png)

Instalasi:

![Install](screenshots/06-install.png)

---

## Troubleshooting

Lihat [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) untuk tool missing, hasil kosong, rate limiting, dan notes Termux.

---

## Changelog

Lihat [CHANGELOG.md](CHANGELOG.md).

## Lisensi

MIT — lihat [LICENSE](LICENSE).
