#!/data/data/com.termux/files/usr/bin/bash

set -o pipefail

PROJECT_DIR="$HOME/HXurn-Universal-Downloader"
CONFIG="$HOME/.config/hxurn/hxud"
DOWNLOAD="$HOME/storage/downloads/HXUD"
HISTORY="$CONFIG/history/downloads.log"
LOG="$CONFIG/logs/hxud.log"

mkdir -p "$CONFIG"/{engines,history,logs}
mkdir -p "$DOWNLOAD"/{Facebook,Instagram,TikTok,Twitter,Reddit,YouTube,Live,Other}

source "$PROJECT_DIR/engines/engine-loader.sh"

detect_platform() {
    local url="${1,,}"

    case "$url" in
        *youtube.com*|*youtu.be*) echo "YouTube" ;;
        *facebook.com*|*fb.watch*) echo "Facebook" ;;
        *instagram.com*) echo "Instagram" ;;
        *tiktok.com*) echo "TikTok" ;;
        *twitter.com*|*x.com*) echo "Twitter" ;;
        *reddit.com*|*redd.it*) echo "Reddit" ;;
        *) echo "Other" ;;
    esac
}

run_task() {
    local engine="$1"
    local platform="$2"
    local url="$3"
    local result
    shift 3

    echo
    echo "Platform : $platform"
    echo "Engine   : $engine"
    echo "Folder   : $DOWNLOAD/$platform"
    echo

    if "$@" 2>&1 | tee -a "$LOG"; then
        result="SUCCESS"
    else
        result="FAILED"
    fi

    printf '%s\t%s\t%s\t%s\t%s\n' \
        "$(date '+%F %T')" "$engine" "$platform" "$result" "$url" \
        >> "$HISTORY"

    echo
    echo "Result: $result"
}

get_url() {
    read -r -p "Enter URL: " url

    if [[ ! "$url" =~ ^https?:// ]]; then
        echo "Invalid URL."
        return 1
    fi

    return 0
}

pause_menu() {
    echo
    read -r -p "Press Enter to continue..."
}
center_line() {
    local line="$1"
    printf "%*s%s\n" "$(( (70 - ${#line}) / 2 ))" "" "$line"
}

while true; do
    clear

    GREEN_DARK=$'\033[38;5;22m'
    PURPLE=$'\033[38;5;129m'
    ORANGE=$'\033[38;5;208m'
    BLUE=$'\033[94m'
    WHITE=$'\033[97m'
    CYAN=$'\033[96m'
    RESET=$'\033[0m'

    printf '\033[38;5;51m'
    printf '%s\n' '   :====-:         :::::::'
    printf '\033[38;5;45m'
    printf '%s\n' '  :%::::=*     :-=+==========-:'
    printf '\033[38;5;39m'
    printf '%s\n' '  :*=:  :#  :=+=-:@=:      ::-+=:'
    printf '\033[38;5;99m'
    printf '%s\n' '    -=+- #-:*-:  ++-===-:::::-++*:'
    printf '\033[38;5;135m'
    printf '%s\n' '      -%:::-%  :*+   :-+*====@- -#:'
    printf '\033[38;5;171m'
    printf '%s\n' '       =*:  =+:+=      =+    =*  #-'
    printf '\033[38;5;213m'
    printf '%s\n' '        :===--+*-:::   #-     *= #-'
    printf '\033[38;5;51m'
    printf '%s\n' '        -=-=#: :=-=====#=--:::-%=+-+-:'
    printf '\033[38;5;45m'
    printf '%s\n' '       =*:-#:  =+------:--===+--*:==-:'
    printf '\033[38;5;39m'
    printf '%s\n' '       #- ++  :%::---=====-=:+- =*'
    printf '\033[38;5;99m'
    printf '%s\n' '     -*=:++:::++          :%-=#: *= :'
    printf '\033[38;5;135m'
    printf '%s\n' '     -=--+=====:          :==:====-'
    printf '\033[0m'

    printf '%b' "$PURPLE"
    printf '%s\n' '--------------------------------------------------------------------'
    printf '\033[1;96m'
    printf '%s\n' '                         HXUD'
    printf '\033[0m'

    printf '%b' "$CYAN"
    printf '%s\n' '                    v0.1.0  @HXurn'   
    printf '%b' "$PURPLE"
    printf '%s\n' '--------------------------------------------------------------------'
    printf '%b' "$ORANGE"
    printf '%s\n' 'SELECT MODE'
    printf '%b' "$PURPLE"
    printf '%s\n' '--------------------------------------------------------------------'

    printf '%b' "$BLUE"; printf '%s' ' 01'; printf '%b' "$WHITE"; printf '%s\n' '  Download Video'
    printf '%b' "$BLUE"; printf '%s' ' 02'; printf '%b' "$WHITE"; printf '%s\n' '  Download Images'
    printf '%b' "$BLUE"; printf '%s' ' 03'; printf '%b' "$WHITE"; printf '%s\n' '  Live Stream'
    printf '%b' "$BLUE"; printf '%s' ' 04'; printf '%b' "$WHITE"; printf '%s\n' '  Direct Download'
    printf '%b' "$BLUE"; printf '%s' ' 05'; printf '%b' "$WHITE"; printf '%s\n' '  Convert Media'
    printf '%b' "$BLUE"; printf '%s' ' 06'; printf '%b' "$WHITE"; printf '%s\n' '  Download History'
    printf '%b' "$BLUE"; printf '%s' ' 00'; printf '%b' "$WHITE"; printf '%s\n' '  Exit'

    printf '%b' "$PURPLE"
    printf '%s\n' '--------------------------------------------------------------------'
    printf '%b' "$RESET"

    read -r -p "Select option: " choice

    case "$choice" in
        1|01)
            if get_url; then
                platform=$(detect_platform "$url")

                if load_engine yt-dlp && load_engine ffmpeg; then
                    if run_task "yt-dlp" "$platform" "$url" \
                        yt-dlp --newline \
                        --format "bestvideo+bestaudio/best" \
                        --merge-output-format "$MERGE_FORMAT" \
                        --retries "$RETRIES" \
                        --fragment-retries "$FRAGMENT_RETRIES" \
                        -P "$DOWNLOAD/$platform" \
                        -o "$OUTPUT_TEMPLATE" "$url"; then

                        echo
                        echo "Converting video to Android-compatible format..."

                        find "$DOWNLOAD/$platform" -maxdepth 1 -type f \
                            -mmin -10 \( -iname '*.mp4' -o -iname '*.mkv' -o -iname '*.webm' \) \
                            -print0 |
                        while IFS= read -r -d '' file; do
                            temp="${file%.*}.hxud-temp.mp4"

                            if ffmpeg -hide_banner -loglevel error -n \
                                -i "$file" \
                                -map 0:v:0 -map '0:a:0?' \
                                -c:v libx264 -preset ultrafast \
                                -crf 23 -pix_fmt yuv420p \
                                -c:a aac -b:a 128k \
                                -movflags +faststart "$temp"; then

                                if ffprobe -v error -select_streams v:0 \
                                    -show_entries stream=codec_name \
                                    -of csv=p=0 "$temp" | grep -qx h264 &&
                                   ffprobe -v error -select_streams a:0 \
                                    -show_entries stream=codec_name \
                                    -of csv=p=0 "$temp" | grep -qx aac; then
                                    mv -f "$temp" "${file%.*}.mp4"
                                    [[ "$file" == "${file%.*}.mp4" ]] || rm -f "$file"
                                    echo "Converted: ${file%.*}.mp4"
                                else
                                    rm -f "$temp"
                                    echo "Conversion validation failed: $file"
                                fi
                            else
                                rm -f "$temp"
                                echo "Conversion failed: $file"
                            fi
                        done
                    fi
                fi
            fi
            pause_menu
            ;;
        2|02)
            if get_url; then
                platform=$(detect_platform "$url")

                if load_engine gallery-dl; then
                    run_task "gallery-dl" "$platform" "$url" \
                        gallery-dl \
                        -D "$DOWNLOAD/$platform" \
                        -R "$RETRIES" \
                        --http-timeout "$TIMEOUT" "$url"
                fi
            fi
            pause_menu
            ;;

        3|03)
            if get_url; then
                platform="Live"
                output="$DOWNLOAD/Live/live_$(date '+%Y%m%d_%H%M%S').$OUTPUT_EXTENSION"

                if load_engine streamlink; then
                    run_task "streamlink" "$platform" "$url" \
                        streamlink \
                        --retry-open "$RETRY_OPEN" \
                        --retry-streams "$RETRY_STREAMS_DELAY" \
                        --retry-max "$RETRY_MAX" \
                        -o "$output" "$url" "$STREAM_QUALITY"
                fi
            fi
            pause_menu
            ;;

        4|04)
            if get_url; then
                platform=$(detect_platform "$url")

                if load_engine aria2c; then
                    run_task "aria2c" "$platform" "$url" \
                        aria2c \
                        --max-connection-per-server="$CONNECTIONS" \
                        --split="$SPLIT" \
                        --max-tries="$RETRIES" \
                        --timeout="$TIMEOUT" \
                        --continue="$CONTINUE" \
                        --auto-file-renaming="$AUTO_RENAME" \
                        -d "$DOWNLOAD/$platform" "$url"
                fi
            fi
            pause_menu
            ;;

        5|05)
            read -r -p "Input file: " input
            read -r -p "Output file: " output

            if [[ -f "$input" && -n "$output" ]]; then
                if load_engine ffmpeg; then
                    overwrite_flag="-n"
                    [[ "$OVERWRITE" == "true" ]] && overwrite_flag="-y"

                    run_task "ffmpeg" "Other" "$input" \
                        ffmpeg "$overwrite_flag" -i "$input" \
                        -c:v "$VIDEO_CODEC" \
                        -c:a "$AUDIO_CODEC" "$output"
                fi
            else
                echo "Input file not found or output is empty."
            fi
            pause_menu
            ;;

        6|06)
            if [[ -f "$HISTORY" ]]; then
                cat "$HISTORY"
            else
                echo "No download history yet."
            fi
            pause_menu
            ;;

        0|00)
            echo "HXUD closed."
            exit 0
            ;;

        *)
            echo "Invalid option."
            pause_menu
            ;;
    esac
done
