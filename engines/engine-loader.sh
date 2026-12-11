#!/data/data/com.termux/files/usr/bin/bash

ENGINE_DIR="$HOME/HXurn-Universal-Downloader/engines"
load_engine() {
    local engine="$1"
    local config="$ENGINE_DIR/$engine.conf"

    if [[ ! -f "$config" ]]; then
        echo "Config tidak ditemukan: $engine"
        return 1
    fi

    source "$config"

    if [[ "$ENGINE_ENABLED" != "true" ]]; then
        echo "Engine dinonaktifkan: $engine"
        return 1
    fi

    if ! command -v "$ENGINE_NAME" >/dev/null 2>&1; then
        echo "Program tidak ditemukan: $ENGINE_NAME"
        return 1
    fi

    echo "Engine siap: $ENGINE_NAME"
    return 0
}
