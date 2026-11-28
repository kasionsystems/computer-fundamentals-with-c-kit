#!/usr/bin/env bash
# ==============================================================================
# AUTOMATED CODE CHECKER (C programming fundamentals)
#
# Usage:
#   ./check.sh [-linux | -mac] [--lenient] [--asan] <source_file.c> <tests.txt>
#
#   -linux     Run with Linux / WSL settings  (also accepted: --linux)
#   -mac       Run with macOS settings        (also accepted: --mac)
#              Leave both out and the checker detects the system itself.
#              Passing the wrong one (e.g. -mac on Linux) stops with an error.
#              What changes per system:
#                * compiler hint:  Linux -> sudo apt install gcc
#                                  macOS -> xcode-select --install (gcc = clang)
#                * time limit:     Linux -> timeout
#                                  macOS -> gtimeout (brew install coreutils),
#                                           else a perl fallback
#                * crash codes:    macOS also reports SIGBUS (138) for bad memory
#                * --asan leaks:   Linux -> memory-leak check ON
#                                  macOS -> OFF (not supported on Apple Silicon)
#
#   --lenient  Ignore trailing whitespace and a missing final newline.
#              (Default is STRICT: output must match byte-for-byte, so trailing
#              spaces and a missing final '\n' are reported as failures.)
#   --asan     Also compile with AddressSanitizer + UndefinedBehaviorSanitizer:
#              catches out-of-bounds array access, use of invalid pointers and
#              signed-overflow / division undefined behaviour while the program
#              runs. (It does NOT detect reading uninitialised variables.)
#              (required from Episode 9, arrays, onwards; useful from Episode 1).
#
# Test file format (one block per test case; lines are taken verbatim):
#
#   IN:
#   5
#   1 2 3 4 5
#   OUT:
#   5 4 3 2 1
#   END
#
#   * Every line between IN: and OUT: is fed to stdin, each ending in '\n'.
#     A blank line there means "the user pressed Enter on an empty line".
#     IN: followed immediately by OUT: means "no input at all".
#   * Every line between OUT: and END is expected output, each ending in '\n'.
#     OUT: followed immediately by END means "the program must print nothing".
#   * Lines starting with '#' outside a block are comments.
#
# Works on Linux, WSL and macOS (bash 3.2+). On Windows, use WSL.
# ==============================================================================

STRICT=1
ASAN=0
PLATFORM=
while [ $# -gt 0 ]; do
    case "$1" in
        -linux|--linux) PLATFORM=linux; shift ;;
        -mac|--mac|-macos|--macos) PLATFORM=mac; shift ;;
        --lenient) STRICT=0; shift ;;
        --asan)    ASAN=1; shift ;;
        --) shift; break ;;
        -*) echo "Unknown option: $1"; exit 2 ;;
        *) break ;;
    esac
done

if [ -t 1 ]; then
    RED=$'\033[31m'; GRN=$'\033[32m'; YEL=$'\033[33m'; BLU=$'\033[34m'; RST=$'\033[0m'
else
    RED=; GRN=; YEL=; BLU=; RST=
fi

if [ "$#" -ne 2 ]; then
    echo "${RED}[ERROR] Missing parameters!${RST}"
    echo "Usage: $0 [-linux | -mac] [--lenient] [--asan] <source_file.c> <tests.txt>"
    exit 2
fi

# ---- 0. Platform --------------------------------------------------------------
case "$(uname -s 2>/dev/null)" in
    Linux*)  DETECTED=linux ;;
    Darwin*) DETECTED=mac ;;
    *)       DETECTED=unknown ;;
esac
if [ -z "$PLATFORM" ]; then
    if [ "$DETECTED" = unknown ]; then
        echo "${RED}[ERROR] Unsupported system '$(uname -s 2>/dev/null)'. On Windows, run the checker inside WSL.${RST}"
        exit 2
    fi
    PLATFORM=$DETECTED
elif [ "$PLATFORM" != "$DETECTED" ]; then
    echo "${RED}[ERROR] You passed -$PLATFORM, but this machine is ${DETECTED}. Use -$DETECTED (or leave the option out).${RST}"
    exit 2
fi

if [ "$PLATFORM" = linux ]; then
    GCC_HINT="Install it with: sudo apt install gcc   (Fedora: sudo dnf install gcc)"
    SANITIZER_ENV="ASAN_OPTIONS=detect_leaks=1"
    LEAK_NOTE="memory-leak check ON"
else
    GCC_HINT="Install the Xcode Command Line Tools: xcode-select --install"
    SANITIZER_ENV="ASAN_OPTIONS=detect_leaks=0"     # LeakSanitizer is not supported on Apple Silicon
    LEAK_NOTE="memory-leak check not available on macOS"
fi
command -v gcc >/dev/null 2>&1 || { echo "${RED}[ERROR] gcc not found. $GCC_HINT${RST}"; exit 2; }

SOURCE_FILE=$1
TEST_DEFS=$2
TIME_LIMIT=2

[ -f "$SOURCE_FILE" ] || { echo "${RED}[ERROR] Source file not found: $SOURCE_FILE${RST}"; exit 2; }
[ -f "$TEST_DEFS" ]   || { echo "${RED}[ERROR] Test file not found: $TEST_DEFS${RST}"; exit 2; }

WORK=$(mktemp -d 2>/dev/null || mktemp -d -t cchk)
trap 'rm -rf "$WORK"' EXIT
EXE_FILE="$WORK/prog.out"

# ---- 1. Compile ---------------------------------------------------------------
CFLAGS="-Wall -Wextra -Werror"
[ "$ASAN" -eq 1 ] && CFLAGS="$CFLAGS -g -fsanitize=address,undefined -fno-omit-frame-pointer"
echo "${BLU}[0/3] Platform: $PLATFORM$( [ "$ASAN" -eq 1 ] && echo " · sanitizers on, $LEAK_NOTE" )${RST}"
echo "${BLU}[1/3] Compiling: gcc $CFLAGS ...${RST}"
if ! gcc $CFLAGS "$SOURCE_FILE" -o "$EXE_FILE" -lm 2> "$WORK/compile.log"; then
    cat "$WORK/compile.log"
    echo "${RED}[FAIL] Compilation error or warning. An automated checker would reject this program.${RST}"
    exit 1
fi
echo "${GRN}[PASS] Code compiled cleanly without warnings.${RST}"

# ---- 2. Parse test definitions -----------------------------------------------
echo "${BLU}[2/3] Parsing test cases and running...${RST}"
awk -v dir="$WORK" '
    BEGIN { mode = ""; n = 0 }
    { sub(/\r$/, "") }                       # tolerate CRLF test files
    mode == "" && /^[ \t]*#/ { next }
    mode == "" && /^[ \t]*$/ { next }
    $0 == "IN:" && mode == "" {
        n++; mode = "in"; f = dir "/case" n ".in"; printf "" > f; next
    }
    $0 == "OUT:" && mode == "in" {
        close(f); mode = "out"; f = dir "/case" n ".exp"; printf "" > f; next
    }
    $0 == "END" && mode == "out" { close(f); mode = ""; next }
    mode == "in" || mode == "out" { print > f; next }
    { printf "Malformed test file at line %d: %s\n", NR, $0 > "/dev/stderr"; bad = 1 }
    END {
        if (mode != "") { print "Unterminated test block (missing END)" > "/dev/stderr"; bad = 1 }
        print n > (dir "/count")
        exit bad
    }
' "$TEST_DEFS" || { echo "${RED}[ERROR] Could not parse $TEST_DEFS${RST}"; exit 2; }

total_tests=$(cat "$WORK/count")
if [ "$total_tests" -eq 0 ]; then
    echo "${RED}[ERROR] No test cases found in $TEST_DEFS${RST}"
    exit 2
fi

run_limited() {   # run with a time limit; exit 124 (timeout/gtimeout) or 142 (perl alarm) = too slow
    if [ "$PLATFORM" = linux ] && command -v timeout >/dev/null 2>&1; then
        env $SANITIZER_ENV timeout "$TIME_LIMIT" "$@"
    elif command -v gtimeout >/dev/null 2>&1; then
        env $SANITIZER_ENV gtimeout "$TIME_LIMIT" "$@"
    elif command -v timeout >/dev/null 2>&1; then
        env $SANITIZER_ENV timeout "$TIME_LIMIT" "$@"
    else
        env $SANITIZER_ENV perl -e 'alarm shift; exec @ARGV or exit 127' "$TIME_LIMIT" "$@"
    fi
}

normalise() {   # lenient mode: strip trailing whitespace per line and trailing blank lines
    sed -e 's/[[:space:]]*$//' "$1" | awk '{ a[NR] = $0 } END { n = NR; while (n > 0 && a[n] == "") n--; for (i = 1; i <= n; i++) print a[i] }'
}

show() {        # print a file with invisible characters made visible
    if [ ! -s "$1" ]; then echo "     <no output>"; return; fi
    local body
    body=$(sed -e 's/ /·/g' -e "s/$(printf '\t')/→/g" -e 's/$/$/' "$1")
    if [ -n "$(tail -c 1 "$1")" ]; then
        printf '%s\n' "${body%\$}" | sed 's/^/     /'
        echo "     (no newline at end of output)"
    else
        printf '%s\n' "$body" | sed 's/^/     /'
    fi
}

passed_count=0
i=1
while [ "$i" -le "$total_tests" ]; do
    in="$WORK/case$i.in"; exp="$WORK/case$i.exp"; act="$WORK/case$i.act"
    printf "Test Case #%d: " "$i"

    run_limited "$EXE_FILE" < "$in" > "$act" 2> "$WORK/case$i.err"
    status=$?

    if [ $status -eq 124 ] || [ $status -eq 142 ]; then
        echo "${RED}[TIMEOUT]${RST} (> ${TIME_LIMIT}s: infinite loop or waiting for input that never comes?)"
    elif [ $status -eq 139 ] || [ $status -eq 138 ]; then
        sig=SIGSEGV; [ $status -eq 138 ] && sig=SIGBUS
        echo "${RED}[CRASH: $sig]${RST} (invalid memory access, e.g. outside an array; macOS often reports this as SIGBUS)"
        [ -s "$WORK/case$i.err" ] && head -20 "$WORK/case$i.err" | sed 's/^/     /'
    elif [ $status -eq 134 ]; then
        echo "${RED}[CRASH: SIGABRT]${RST} (the program aborted: a failed assert or a sanitizer report)"
        [ -s "$WORK/case$i.err" ] && head -20 "$WORK/case$i.err" | sed 's/^/     /'
    elif [ $status -ne 0 ]; then
        echo "${RED}[RUNTIME ERROR]${RST} (exit code $status; main() must return 0)"
        [ -s "$WORK/case$i.err" ] && head -20 "$WORK/case$i.err" | sed 's/^/     /'
    else
        if [ "$STRICT" -eq 1 ]; then
            cmp -s "$exp" "$act"; same=$?
        else
            normalise "$exp" > "$exp.n"; normalise "$act" > "$act.n"
            cmp -s "$exp.n" "$act.n"; same=$?
        fi
        if [ $same -eq 0 ]; then
            echo "${GRN}[SUCCESS]${RST}"
            passed_count=$((passed_count + 1))
        else
            echo "${RED}[WRONG ANSWER]${RST}   (· = space, \$ = end of line)"
            echo "   Input fed:"
            if [ -s "$in" ]; then sed 's/^/     /' "$in"; else echo "     <no input>"; fi
            echo "   Expected:"; show "$exp"
            echo "   Received:"; show "$act"
            if [ -s "$WORK/case$i.err" ]; then   # e.g. UBSan: "signed integer overflow"
                echo "   ${YEL}Program error output (stderr):${RST}"
                grep -v '^SUMMARY:' "$WORK/case$i.err" | head -8 | sed -e "s|$WORK/||g" -e 's/^/     /'
            fi
            if [ "$STRICT" -eq 1 ]; then
                normalise "$exp" > "$exp.n"; normalise "$act" > "$act.n"
                cmp -s "$exp.n" "$act.n" && echo "   ${YEL}Hint: only whitespace differs (trailing spaces / missing or extra newline).${RST}"
            fi
        fi
    fi
    i=$((i + 1))
done

echo "${BLU}[3/3] Analysis complete.${RST}"
if [ "$passed_count" -eq "$total_tests" ]; then
    echo "${GRN}[RESULT] All tests passed ($passed_count/$total_tests).${RST}"
    exit 0
else
    echo "${YEL}[RESULT] Passed $passed_count of $total_tests tests.${RST}"
    exit 1
fi
