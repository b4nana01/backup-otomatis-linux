
#!/bin/bash
# lock.sh
# Mengatur penguncian proses backup menggunakan flock

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/config.sh"

LOCK_FILE="$PROJECT_ROOT/output/backup.lock"

# Memastikan direktori output tersedia
mkdir -p "$PROJECT_ROOT/output"

# Fungsi untuk mendapatkan lock
acquire_lock() {
    exec 200>"$LOCK_FILE"

    if flock -n 200; then
        echo "[OK] Lock berhasil diperoleh."
        return 0
    else
        echo "[ERROR] Proses backup lain sedang berjalan." >&2
        return 1
    fi
}

# Fungsi untuk melepaskan lock
release_lock() {
    flock -u 200
    exec 200>&-
    echo "[OK] Lock berhasil dilepaskan."
}
