#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
no_cache=
for arg in "$@"; do
    case "$arg" in
        --no-cache|--no-cache=*) no_cache="$arg" ;;
    esac
done

bash "$SCRIPT_DIR/../jazzy-webots-tb3/build.sh" ${no_cache:+"$no_cache"}

docker build \
    -t sylvarg/ros2-desktop-vnc:jazzy-webots-tb3-ned2 \
    "$@" \
    "$SCRIPT_DIR"
