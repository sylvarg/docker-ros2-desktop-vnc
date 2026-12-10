#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../jazzy-webots/build-common.sh"

# Forward platform, cache and publication options to the parent build.
PARENT_BUILD=("$SCRIPT_DIR/../jazzy-webots-tb3/build.sh")
NEXT_IS_PLATFORM=false
for argument in "$@"; do
    if [[ "$NEXT_IS_PLATFORM" == true ]]; then
        PARENT_BUILD+=(--platform "$argument")
        NEXT_IS_PLATFORM=false
    elif [[ "$argument" == --platform ]]; then
        NEXT_IS_PLATFORM=true
    else
        case "$argument" in
            --platform=*|--no-cache|--no-cache=*|--push|--push=*) PARENT_BUILD+=("$argument") ;;
        esac
    fi
done
if [[ "$NEXT_IS_PLATFORM" == true ]]; then
    printf '%s\n' '--platform requires a value.' >&2
    exit 2
fi

bash "${PARENT_BUILD[@]}"

build_webots_image "$SCRIPT_DIR" \
    -t sylvarg/ros2-desktop-vnc:jazzy-webots-tb3-ned2 \
    "$@"
