#!/bin/sh
# Drop into the Alpine Linux container (Rust toolchain) with ./main mounted at /main.
# Works as-is on macOS and Linux. For Windows, use run.bat.
# Usage: ./run.sh                -> interactive shell
#        ./run.sh cargo build    -> run one command and exit
set -e
IMAGE=rust-learning
docker build -q -t "$IMAGE" . >/dev/null

# Only request a pseudo-TTY when we actually have one (interactive terminal).
# Non-interactive shells (e.g. run from scripts/agents) must not pass -t.
if [ -t 0 ] && [ -t 1 ]; then
  TTY_FLAGS="-it"
else
  TTY_FLAGS="-i"
fi

docker run --rm $TTY_FLAGS \
  --cap-add=SYS_PTRACE \
  -v "$(pwd)/main:/main" \
  "$IMAGE" "$@"
