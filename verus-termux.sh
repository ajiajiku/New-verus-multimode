#!/data/data/com.termux/files/usr/bin/bash
set -u

APP="$HOME/.config/verus-termux-miner"
CFG="$APP/config"
FLAG="$APP/autostart.enabled"
mkdir -p "$APP"
chmod 700 "$APP"

load_cfg() {
  WALLET=""
  WORKER="aji"
  THREADS="8"
  POOL_PROVIDER="vipor"
  MINING_MODE="pool"
  if [ -f "$CFG" ]; then
    WALLET="$(sed -n 's/^WALLET=//p' "$CFG" | head -1)"
    WORKER="$(sed -n 's/^WORKER=//p' "$CFG" | head -1)"
    THREADS="$(sed -n 's/^THREADS=//p' "$CFG" | head -1)"
    POOL_PROVIDER="$(sed -n 's/^POOL_PROVIDER=//p' "$CFG" | head -1)"
    MINING_MODE="$(sed -n 's/^MINING_MODE=//p' "$CFG" | head -1)"
  fi
  [ -n "$WORKER" ] || WORKER="aji"
  [ -n "$THREADS" ] || THREADS="8"
  [ -n "$POOL_PROVIDER" ] || POOL_PROVIDER="vipor"
  [ -n "$MINING_MODE" ] || MINING_MODE="pool"
}

save_cfg() {
  umask 077
  printf 'WALLET=%s\nWORKER=%s\nTHREADS=%s\nPOOL_PROVIDER=%s\nMINING_MODE=%s\n' \
    "$WALLET" "$WORKER" "$THREADS" "$POOL_PROVIDER" "$MINING_MODE" > "$CFG"
  chmod 600 "$CFG"
}

running() {
  ps -A 2>/dev/null | grep -q '[p]rimo-arm-miner'
}

pool_details() {
  case "$POOL_PROVIDER:$MINING_MODE" in
    vipor:pool) POOL="stratum+tcp://sg.vipor.net:5040"; PASSWORD="x" ;;
    vipor:solo) POOL="stratum+tcp://sg.vipor.net:5045"; PASSWORD="x" ;;
    luckpool:pool) POOL="stratum+tcp://ap.luckpool.net:3960"; PASSWORD="x" ;;
    luckpool:hybrid) POOL="stratum+tcp://ap.luckpool.net:3960"; PASSWORD="x,hybrid" ;;
    *) echo "Kombinasi pool/mode tidak didukung."; return 1 ;;
  esac
}

start_mining() {
  load_cfg
  command -v primo-arm-miner >/dev/null 2>&1 || {
    echo "Miner belum terpasang. Pilih menu 1."
    return 1
  }
  [ -n "$WALLET" ] || {
    echo "Wallet belum diatur. Pilih menu 2."
    return 1
  }
  pool_details || return 1
  echo "Pool: $POOL_PROVIDER | Mode: $MINING_MODE | Thread: $THREADS"
  echo "Mining dimulai. Tekan Ctrl+C untuk menghentikan."
  exec primo-arm-miner -a verus -o "$POOL" -u "$WALLET.$WORKER" -p "$PASSWORD" -t "$THREADS"
}

install_miner() {
  pkg update -y &&
  pkg install -y curl libcurl libjansson &&
  curl -fL https://primolab.dev/install.sh -o "$HOME/primo-install.sh" &&
  sh "$HOME/primo-install.sh"
}

configure_wallet() {
  load_cfg
  printf "Wallet VRSC: "
  read -r v
  [ -n "$v" ] && WALLET="$v"

  printf "Worker [%s]: " "$WORKER"
  read -r v
  [ -n "$v" ] && WORKER="$v"

  printf "Thread [%s]: " "$THREADS"
  read -r v
  [ -n "$v" ] && THREADS="$v"

  case "$THREADS" in
    *[!0-9]*|"") echo "Thread tidak valid."; return 1 ;;
  esac
  [ "$THREADS" -ge 1 ] && [ "$THREADS" -le 64 ] || {
    echo "Thread harus antara 1 sampai 64."
    return 1
  }
  [ -n "$WALLET" ] || {
    echo "Wallet wajib diisi."
    return 1
  }
  save_cfg
  echo "Konfigurasi wallet disimpan."
}

select_pool_mode() {
  load_cfg
  echo
  echo "Pilih pool:"
  echo "1. Vipor (Singapore)"
  echo "2. LuckPool (Asia-Pacific)"
  printf "Pilihan [1/2]: "
  read -r c
  case "$c" in
    1) POOL_PROVIDER="vipor" ;;
    2) POOL_PROVIDER="luckpool" ;;
    *) echo "Pilihan tidak valid."; return 1 ;;
  esac

  echo
  echo "Pilih mode:"
  if [ "$POOL_PROVIDER" = "vipor" ]; then
    echo "1. Pool Mining"
    echo "2. Solo Mining"
    printf "Pilihan [1/2]: "
    read -r c
    case "$c" in
      1) MINING_MODE="pool" ;;
      2) MINING_MODE="solo" ;;
      *) echo "Pilihan tidak valid."; return 1 ;;
    esac
  else
    echo "1. Pool Mining"
    echo "2. Hybrid Solo"
    printf "Pilihan [1/2]: "
    read -r c
    case "$c" in
      1) MINING_MODE="pool" ;;
      2) MINING_MODE="hybrid" ;;
      *) echo "Pilihan tidak valid."; return 1 ;;
    esac
  fi

  pool_details || return 1
  save_cfg
  echo "Tersimpan: $POOL_PROVIDER / $MINING_MODE"
}

enable_auto() {
  load_cfg
  [ -n "$WALLET" ] || {
    echo "Atur wallet dulu (menu 2)."
    return 1
  }
  pool_details || return 1
  command -v primo-arm-miner >/dev/null 2>&1 || {
    echo "Install miner dulu (menu 1)."
    return 1
  }

  cp "$0" "$APP/verus-termux.sh" || return 1
  chmod 700 "$APP/verus-termux.sh"

  cat > "$APP/autostart.sh" <<'HOOK'
case "$-" in
  *i*) ;;
  *) return ;;
esac
A="$HOME/.config/verus-termux-miner"
if [ -f "$A/autostart.enabled" ] &&
   ! ps -A 2>/dev/null | grep -q '[p]rimo-arm-miner'; then
  "$A/verus-termux.sh" --auto-start
fi
HOOK

  touch "$HOME/.bashrc"
  if ! grep -q 'VERUS_TERMUX_AUTOSTART' "$HOME/.bashrc"; then
    printf '\n# VERUS_TERMUX_AUTOSTART\n[ -f "$HOME/.config/verus-termux-miner/autostart.sh" ] && . "$HOME/.config/verus-termux-miner/autostart.sh"\n' >> "$HOME/.bashrc"
  fi
  touch "$FLAG"
  chmod 600 "$FLAG"
  echo "Auto Mining aktif. Buka sesi Termux baru untuk menguji."
}

if [ "${1:-}" = "--auto-start" ]; then
  if [ -f "$FLAG" ] && ! running; then
    start_mining
  fi
  exit 0
fi

[ -n "${PREFIX:-}" ] && [ "$(uname -m)" = "aarch64" ] || {
  echo "Jalankan di Termux ARM64 (aarch64)."
  exit 1
}

while true; do
  load_cfg
  echo
  echo "=== NEW VERUS MULTIMODE ==="
  echo "Pool: $POOL_PROVIDER | Mode: $MINING_MODE | Thread: $THREADS"
  echo "1. Install / Update Miner"
  echo "2. Configure Wallet / Worker / Thread"
  echo "3. Select Pool & Mining Mode"
  echo "4. Start Mining"
  if [ -f "$FLAG" ]; then
    echo "5. Disable Auto Mining"
  else
    echo "5. Enable Auto Mining"
  fi
  echo "6. Exit"
  printf "Pilih: "
  read -r c
  case "$c" in
    1) install_miner ;;
    2) configure_wallet ;;
    3) select_pool_mode ;;
    4) start_mining ;;
    5)
      if [ -f "$FLAG" ]; then
        rm -f "$FLAG"
        echo "Auto Mining nonaktif."
      else
        enable_auto
      fi
      ;;
    6) exit 0 ;;
    *) echo "Pilihan salah." ;;
  esac
done
