#!/bin/bash
# Run the transcriber with the project's venv, from any directory.
# Usage:
#   ./transcribe.sh [options] <file-or-folder> [...]   transcribe files     (see --help)
#   ./transcribe.sh                                    open the live dictation window
#   ./transcribe.sh --dictate [options]                live dictation with options
#                                                      (alias: --live; see --dictate --help)
#
# Safe to source (". transcribe.sh ..."): all errors are reported with return
# codes, never "exit", and the work runs in a subshell so "set -euo pipefail"
# and "exec" cannot affect or close your interactive shell.

transcribe_main() {
    local here py
    here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || return 1
    py="$here/venv/bin/python"
    if [[ ! -x "$py" ]]; then
        echo "ERROR: venv not found. Run $here/bootstrap.sh first." >&2
        return 1
    fi

    # Fallback tools installed by bootstrap (e.g. ffmpeg) live in venv/bin. Added at
    # the end of PATH so system versions (Homebrew's ffmpeg) are preferred.
    export PATH="$PATH:$here/venv/bin"

    if [[ $# -eq 0 ]]; then
        "$py" "$here/transcribe_app.py"
        return $?
    fi
    case "$1" in
        --dictate|--live)
            shift
            "$py" "$here/transcribe_app.py" "$@"
            return $? ;;
    esac
    "$py" "$here/transcribe.py" "$@"
    return $?
}

# Run in a subshell so strict mode, PATH changes and the function's state stay
# out of the caller's shell whether this file is executed or sourced.
( set -euo pipefail; transcribe_main "$@" )
_transcribe_rc=$?
unset -f transcribe_main

if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
    # Sourced: hand the code back without touching the caller's shell
    # ($_transcribe_rc is expanded before the unset runs).
    eval "unset _transcribe_rc; return $_transcribe_rc"
fi
# Executed as its own process: exiting only ends this script, not your shell.
exit $_transcribe_rc
