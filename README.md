# New Verus Multimode — Termux ARM64

Pengembangan terpisah dari [New-verus](https://github.com/ajiajiku/New-verus). Repository asal tidak diubah.

Script mempertahankan alur dasar Primo ARM Miner, konfigurasi wallet/worker, thread default 8, dan Auto Mining saat sesi shell interaktif Termux dibuka.

## Instalasi

```sh
pkg update && pkg upgrade -y
pkg install git -y
git clone https://github.com/ajiajiku/New-verus-multimode.git
cd New-verus-multimode
chmod +x verus-termux.sh
./verus-termux.sh
```

## Pilihan pool dan mode

| Pool | Mode | Endpoint | Password |
|---|---|---|---|
| Vipor | Pool | `sg.vipor.net:5040` | `x` |
| Vipor | Solo | `sg.vipor.net:5045` | `x` |
| LuckPool AP | Pool | `ap.luckpool.net:3960` | `x` |
| LuckPool AP | Hybrid Solo | `ap.luckpool.net:3960` | `x,hybrid` |

LuckPool Hybrid Solo diaktifkan melalui parameter password `hybrid`. LuckPool Solo murni tidak ditawarkan pada menu karena belum diverifikasi sebagai mode terpisah.

## Menu

1. Install / Update Miner
2. Configure Wallet / Worker / Thread
3. Select Pool & Mining Mode
4. Start Mining
5. Enable / Disable Auto Mining
6. Exit

Wallet disimpan lokal di `~/.config/verus-termux-miner/config` dengan permission terbatas. Masukkan alamat publik wallet saja—jangan pernah memasukkan seed phrase atau private key.

## Catatan

- Target: Termux ARM64 (`aarch64`).
- Thread default 8; sesuaikan dengan suhu dan kemampuan perangkat.
- Auto Mining berjalan saat sesi shell interaktif baru dibuka, bukan auto power-on HP.
- Periksa log miner untuk memastikan pool menerima koneksi dan share diterima.
- Endpoint pool dan parameter dapat berubah; cek dokumentasi resmi sebelum penggunaan.

## Referensi

- Vipor: https://vipor.net/connect/verus
- LuckPool: https://luckpool.net/verus/connect.html
- Primo ARM Miner: https://primolab.dev/install.sh
- Miner releases: https://github.com/pangz-lab/verus_miner-release
