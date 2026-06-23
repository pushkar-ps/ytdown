#!/bin/bash
# ============================================================
#  ytdown - simple, fast YouTube downloader for the terminal
#
#  Usage:
#     ytdown                  -> paste a single link when asked
#     ytdown <youtube-url>    -> skip the link prompt (first run only)
#     ytdown <path-to-file>   -> batch mode, one link per line
#
#  Shortcut: "yt" does the same thing as "ytdown"
# ============================================================

ytdown() {
    local RED='\033[0;31m'
    local GREEN='\033[0;32m'
    local YELLOW='\033[1;33m'
    local CYAN='\033[0;36m'
    local MAGENTA='\033[0;35m'
    local BOLD='\033[1m'
    local NC='\033[0m'

    # ---------- small helpers ----------
    _hr() { printf "${MAGENTA}────────────────────────────────────────────${NC}\n"; }

    _spinner() {
        # _spinner <pid> "message"   -- shows a spinning icon while a background job runs
        local pid=$1
        local msg=$2
        local frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
        local i=0
        tput civis 2>/dev/null
        while kill -0 "$pid" 2>/dev/null; do
            i=$(( (i + 1) % ${#frames} ))
            printf "\r${CYAN}%s${NC} %s" "${frames:$i:1}" "$msg"
            sleep 0.1
        done
        printf "\r\033[K"
        tput cnorm 2>/dev/null
    }

    _banner() {
        echo -e "${CYAN}${BOLD}"
        echo "  ╭───────────────────────────────────────╮"
        echo "  │   🎬  y t d o w n  by Pushkar Ps 🎵	│"
        echo "  │        your terminal downloader       │"
        echo "  ╰───────────────────────────────────────╯"
        echo -e "${NC}"
    }

    # ---------- check required tools (once) ----------
    if ! command -v yt-dlp &> /dev/null; then
        echo -e "${YELLOW}⚠️  yt-dlp not found.${NC} Install it now? (y/n)"
        read -r ans
        if [[ "$ans" == "y" || "$ans" == "Y" ]]; then
            pip install -U yt-dlp --break-system-packages
        else
            echo -e "${RED}❌ Can't continue without yt-dlp.${NC}"
            return 1
        fi
    fi

    if ! command -v ffmpeg &> /dev/null; then
        echo -e "${YELLOW}⚠️  ffmpeg not found.${NC} Install it now? (y/n)"
        read -r ans
        if [[ "$ans" == "y" || "$ans" == "Y" ]]; then
            sudo apt update && sudo apt install ffmpeg -y
        else
            echo -e "${RED}Without ffmpeg some merges/conversions may fail.${NC}"
        fi
    fi

    _banner

    local first_input="$1"
    local round=0

    # ===================== MAIN LOOP =====================
    while true; do
        round=$((round + 1))
        local input=""
        [[ $round -eq 1 && -n "$first_input" ]] && input="$first_input"

        local links=()

        # ---------- choose link source ----------
        if [[ -z "$input" ]]; then
            echo -e "${CYAN}${BOLD}📋 How do you want to give the link(s)?${NC}"
            select src in "🔗 Paste a single link" "📁 Load links from a .txt file"; do
                case $REPLY in
                    1)
                        echo -e "${CYAN}🔗 Paste the YouTube link:${NC}"
                        read -r input
                        break
                        ;;
                    2)
                        echo -e "${CYAN}${BOLD}🔎 Looking for .txt files in ~/Downloads and current folder...${NC}"
                        local found=()
                        while IFS= read -r f; do found+=("$f"); done < <(find ~/Downloads . -maxdepth 1 -iname "*.txt" 2>/dev/null | sort -u)
                        if [[ ${#found[@]} -eq 0 ]]; then
                            echo -e "${YELLOW}No .txt files found there.${NC}"
                        else
                            local i=1
                            for f in "${found[@]}"; do
                                echo "  $i) 📄 $f"
                                i=$((i + 1))
                            done
                        fi
                        echo -e "${CYAN}Pick a number above, or type the full path to your file:${NC}"
                        read -r pick
                        if [[ "$pick" =~ ^[0-9]+$ ]] && [[ -n "${found[$((pick - 1))]}" ]]; then
                            input="${found[$((pick - 1))]}"
                        else
                            input="$pick"
                        fi
                        break
                        ;;
                    *) echo "Type 1 or 2." ;;
                esac
            done
        fi

        if [[ -f "$input" ]]; then
            mapfile -t links < "$input"
            echo -e "${GREEN}📦 Batch mode: found ${#links[@]} link(s) in $input${NC}"
        elif [[ -n "$input" ]]; then
            links=("$input")
        else
            echo -e "${RED}❌ No file or link given. Aborting.${NC}"
            return 1
        fi

        _hr

        # ---------- audio or video ----------
        echo -e "${CYAN}${BOLD}🎯 What do you want to download?${NC}"
        local mode=""
        select choice in "🎵 Audio" "🎬 Video"; do
            case $REPLY in
                1) mode="audio"; break ;;
                2) mode="video"; break ;;
                *) echo "Type 1 or 2." ;;
            esac
        done

        local fmt=""
        local extra_args=()
        local outdir=""

        # ---------- quality ----------
        if [[ "$mode" == "audio" ]]; then
            echo -e "\n${CYAN}${BOLD}⚙️  Choose audio quality:${NC}"
            select q in \
                "💎 Best (original Opus/M4A - biggest file, no quality loss)" \
                "🔥 High - MP3 320kbps" \
                "⚖️  Medium - MP3 192kbps" \
                "🍃 Low - MP3 128kbps (data saver)" \
                "🧪 Show all formats with exact size (advanced/manual pick)"; do
                case $REPLY in
                    1) fmt="bestaudio"; break ;;
                    2) fmt="bestaudio"; extra_args=(-x --audio-format mp3 --audio-quality 320K); break ;;
                    3) fmt="bestaudio"; extra_args=(-x --audio-format mp3 --audio-quality 192K); break ;;
                    4) fmt="bestaudio"; extra_args=(-x --audio-format mp3 --audio-quality 128K); break ;;
                    5)
                        yt-dlp -F "${links[0]}" > /tmp/ytdown_formats.$$ 2>&1 &
                        _spinner $! "🔎 Fetching available formats..."
                        wait $!
                        cat /tmp/ytdown_formats.$$ && rm -f /tmp/ytdown_formats.$$
                        echo -e "${YELLOW}Type the exact format code shown above (left column):${NC}"
                        read -r fmt
                        break
                        ;;
                    *) echo "Pick 1-5." ;;
                esac
            done
            outdir="$HOME/Downloads/ytdown/Audio"
        else
            echo -e "\n${CYAN}${BOLD}⚙️  Choose video quality:${NC}"
            select q in \
                "💎 Best available (up to 4K)" \
                "🔥 1080p Full HD" \
                "⚖️  720p HD" \
                "🍃 480p (data saver)" \
                "🧪 Show all formats with exact size (advanced/manual pick)"; do
                case $REPLY in
                    1) fmt="bestvideo+bestaudio"; break ;;
                    2) fmt="bestvideo[height<=1080]+bestaudio"; break ;;
                    3) fmt="bestvideo[height<=720]+bestaudio"; break ;;
                    4) fmt="bestvideo[height<=480]+bestaudio"; break ;;
                    5)
                        yt-dlp -F "${links[0]}" > /tmp/ytdown_formats.$$ 2>&1 &
                        _spinner $! "🔎 Fetching available formats..."
                        wait $!
                        cat /tmp/ytdown_formats.$$ && rm -f /tmp/ytdown_formats.$$
                        echo -e "${YELLOW}Type the exact format code shown above (e.g. 137+140):${NC}"
                        read -r fmt
                        break
                        ;;
                    *) echo "Pick 1-5." ;;
                esac
            done
            extra_args=(--merge-output-format mp4)
            outdir="$HOME/Downloads/ytdown/Video"
        fi

        mkdir -p "$outdir"
        _hr

        # ---------- download ----------
        local total=${#links[@]}
        local n=0
        for link in "${links[@]}"; do
            [[ -z "$link" ]] && continue
            n=$((n + 1))
            echo -e "\n${BOLD}${GREEN}⬇️  [$n/$total] Downloading:${NC} $link"
            yt-dlp -f "$fmt" "${extra_args[@]}" \
                --add-metadata \
                -o "$outdir/%(title)s.%(ext)s" \
                "$link"
        done

        _hr
        echo -e "${GREEN}${BOLD}✅ Done!${NC} Saved in: ${CYAN}$outdir${NC}"
        echo -e "📦 Folder size: $(du -sh "$outdir" 2>/dev/null | cut -f1)"
        _hr

        # ---------- ask to repeat ----------
        echo -e "${BOLD}🔁 Download another one? [Y/n]${NC}"
        read -r again
        if [[ "$again" == "n" || "$again" == "N" ]]; then
            echo -e "\n${MAGENTA}${BOLD}👋 All done! Enjoy BKL${NC}\n"
            break
        fi
        echo ""
    done
}

alias yt='ytdown'
