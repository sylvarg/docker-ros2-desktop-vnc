#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

docker build \
    -t sylvarg/ros2-desktop-vnc:humble \
    "$@" \
    "$SCRIPT_DIR"
