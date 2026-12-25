#!/usr/bin/env bash

# ==========================================
#       ETHEREUM CHRISTMAS TERMINAL
# ==========================================

GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
RESET='\033[0m'

COLS=$(tput cols)
TERM_ROWS=$(tput lines)

# Restore terminal when stopped
cleanup() {
    printf '\033[?25h\033[0m\n'
}
trap cleanup EXIT
trap "exit 0" INT TERM

# Check terminal dimensions
if (( COLS < 70 || TERM_ROWS < 25 )); then
    echo "Terminal needs at least 70 columns and 25 rows."
    exit 1
fi

# Hide cursor
printf '\033[?25l'

CENTER=$((COLS / 2))

# Position text on screen
put() {
    printf '\033[%s;%sH%b' "$1" "$2" "$3"
}

center_text() {
    local row=$1
    local color=$2
    local message=$3
    local col=$(( (COLS - ${#message}) / 2 + 1 ))

    put "$row" "$col" "${color}${message}${RESET}"
}

# Rainbow heading
rainbow_text() {
    local message="MERRY CHRISTMAS"
    local colors=("$GREEN" "$YELLOW" "$RED")
    local start=$(( (COLS - ${#message}) / 2 + 1 ))

    for ((i=0; i<${#message}; i++)); do
        put 17 "$((start+i))" \
        "${colors[$((i%3))]}${message:i:1}${RESET}"
    done
}

# Animated Ethereum diamond
draw_eth() {
    local frame=$((frame % 4))

    case $frame in
        0)
            center_text 1 "$YELLOW" "      /\\"
            center_text 2 "$YELLOW" "     /  \\"
            center_text 3 "$GREEN"  "     \\  /"
            center_text 4 "$GREEN"  "      \\/"
            ;;
        1)
            center_text 1 "$YELLOW" "       /\\"
            center_text 2 "$YELLOW" "      /  \\"
            center_text 3 "$GREEN"  "      \\  /"
            center_text 4 "$GREEN"  "       \\/"
            ;;
        2)
            center_text 1 "$YELLOW" "       /\\"
            center_text 2 "$YELLOW" "      / | \\"
            center_text 3 "$GREEN"  "      \\ | /"
            center_text 4 "$GREEN"  "       \\/"
            ;;
        3)
            center_text 1 "$YELLOW" "      <ETH>"
            center_text 2 "$YELLOW" "        /\\"
            center_text 3 "$GREEN"  "        \\/"
            center_text 4 "$GREEN"  "      <ETH>"
            ;;
    esac
}

# Christmas tree
draw_tree() {
    for ((i=1; i<=9; i++)); do
        width=$((2*i+1))
        printf -v stars '%*s' "$width" ''
        stars=${stars// /*}

        local col=$((CENTER-i))
        put "$((4+i))" "$col" "${GREEN}${stars}${RESET}"
    done

    center_text 14 "$YELLOW" "|||||"
    center_text 15 "$YELLOW" "|||||"
}

# Random blinking lights
draw_lights() {
    for ((i=0; i<12; i++)); do
        local row=$((6 + RANDOM % 7))
        local col=$((CENTER - 8 + RANDOM % 17))

        case $((RANDOM % 3)) in
            0) put "$row" "$col" "${RED}●${RESET}" ;;
            1) put "$row" "$col" "${YELLOW}●${RESET}" ;;
            2) put "$row" "$col" "${GREEN}●${RESET}" ;;
        esac
    done
}

# Snow particles
SNOW_COUNT=20
declare -a snow_x snow_y

for ((i=0; i<SNOW_COUNT; i++)); do
    snow_x[i]=$((RANDOM % COLS + 1))
    snow_y[i]=$((RANDOM % TERM_ROWS + 1))
done

draw_snow() {
    for ((i=0; i<SNOW_COUNT; i++)); do
        put "${snow_y[i]}" "${snow_x[i]}" "${YELLOW}.${RESET}"

        snow_y[i]=$((snow_y[i]+1))

        if (( snow_y[i] > TERM_ROWS )); then
            snow_y[i]=1
            snow_x[i]=$((RANDOM % COLS + 1))
        fi
    done
}

# Main animation
frame=0

while true; do

    printf '\033[H\033[2J'

    draw_eth
    draw_tree
    draw_lights
    rainbow_text

    center_text 18 "$GREEN" "May your blocks be blessed!"
    center_text 19 "$YELLOW" "ETHEREUM CHRISTMAS EDITION"

    # Live clock
    center_text 21 "$GREEN" \
        "$(date '+%A, %d %B %Y | %H:%M:%S')"

    # Blinking lights
    if (( frame % 2 == 0 )); then
        center_text 23 "$RED" "*"
        put 23 "$((CENTER-4))" "${GREEN}*${RESET}"
        put 23 "$((CENTER+4))" "${YELLOW}*${RESET}"
    else
        center_text 23 "$YELLOW" "*"
        put 23 "$((CENTER-4))" "${RED}*${RESET}"
        put 23 "$((CENTER+4))" "${GREEN}*${RESET}"
    fi

    center_text 25 "$GREEN" "adeola@ubuntu:~$ HODL THE CHRISTMAS SPIRIT!"

    draw_snow

    ((frame++))

    sleep 0.20

done
