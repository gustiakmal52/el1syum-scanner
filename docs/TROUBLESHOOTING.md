# Troubleshooting

## Tool missing

Normal. Script memakai fallback `curl`/`python3`. Di bagian `CHECK TOOLCHAIN`, baris berbentuk `· nama (missing — fallback curl/python)` bukan error. Pasang tool bila ingin hasil lebih lengkap:

```bash
# Debian/Kali
sudo apt install -y ffuf feroxbuster dirsearch sqlmap jq

# Go binaries
go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install github.com/projectdiscovery/httpx/cmd/httpx@latest
go install github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
go install github.com/projectdiscovery/dnsx/cmd/dnsx@latest
go install github.com/projectdiscovery/katana/cmd/katana@latest
go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
```

## Subdomain kosong

- crt.sh / CertSpotter / OTX bisa timeout. Cek file `evidence-<target>/recon/crt.json`, `certspotter.json`, `otx.json`.
- Pasang `subfinder` atau `amass` untuk hasil lebih banyak.
- Domain baru tanpa sertifikat memang bisa hanya satu entri (domain itu sendiri).

## Host live kosong

- Fallback curl mencoba `https` lalu `http` dengan timeout 6 detik per host.
- Cek koneksi: `curl -I https://target.com`.
- Bila ada proxy, set `HTTPS_PROXY` / `HTTP_PROXY` sebelum menjalankan.

## Port kosong

Fallback hanya memprobe 12 port umum. Pasang `naabu` untuk top-1000:

```bash
naabu -host target.com -top-ports 1000
```

## Wayback lambat

Wayback CDX bisa lama. Gunakan `--no-dir` untuk melewati fuzz, atau batasi target. `sleep_throttle` aktif di mode default; `--fast` menghapus throttle.

## Rate limiting / 429

Turunkan rate:

```bash
el1syum target.com --rate 5 --threads 10 --recon-only
```

## Nuclei tidak jalan

- Cek `command -v nuclei`.
- Update template: `nuclei -update-templates`.
- Skip dengan `--no-nuclei`.

## Termux

```bash
pkg install bash curl python
git clone https://github.com/gustiakmal52/el1syum-scanner.git
cd el1syum-scanner
bash install.sh
```

Ganti `INSTALL_DIR` bila ingin lokasi lain:

```bash
INSTALL_DIR=$HOME/bin bash install.sh
```

## Differential candidate

`exploit/differential.json` berisi kandidat, bukan temuan final. Statusnya `open_proof_gap`. Lakukan replay manual + counterevidence sebelum menulis finding:

```bash
python3 -m json.tool evidence-<target>/exploit/differential.json | less
```

## Error `permission denied`

```bash
chmod +x el1syum.sh
# atau
bash install.sh
```
