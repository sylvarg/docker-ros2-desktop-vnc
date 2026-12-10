#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../jazzy-webots/build-common.sh"

VARIANT=external
case "${1:-}" in
    external|embedded)
        VARIANT=$1
        shift
        ;;
    -h|--help)
        printf 'Usage: bash build.sh [external|embedded] [docker build arguments...]\n'
        exit 0
        ;;
    ''|-*) ;;
    *)
        printf 'Unknown Webots variant: %s (expected external or embedded)\n' "$1" >&2
        exit 2
        ;;
esac

# Forward platform, cache and publication options to the parent build.
PARENT_ARGUMENTS=("$VARIANT")
NEXT_IS_PLATFORM=false
for argument in "$@"; do
    if [[ "$NEXT_IS_PLATFORM" == true ]]; then
        PARENT_ARGUMENTS+=(--platform "$argument")
        NEXT_IS_PLATFORM=false
    elif [[ "$argument" == --platform ]]; then
        NEXT_IS_PLATFORM=true
    else
        case "$argument" in
            --platform=*|--no-cache|--no-cache=*|--push|--push=*) PARENT_ARGUMENTS+=("$argument") ;;
        esac
    fi
done
if [[ "$NEXT_IS_PLATFORM" == true ]]; then
    printf '%s\n' '--platform requires a value.' >&2
    exit 2
fi

bash "$SCRIPT_DIR/../jazzy-webots/build.sh" "${PARENT_ARGUMENTS[@]}"

if [[ "$VARIANT" == embedded ]]; then
    set -- "$@" --platform linux/amd64
fi

build_webots_image "$SCRIPT_DIR" \
    "$@" \
    --build-arg BASE_IMAGE_REPOSITORY=sylvarg/ros2-desktop-vnc \
    --build-arg "WEBOTS_BACKEND=$VARIANT" \
    -t sylvarg/ros2-desktop-vnc:jazzy-webots-rosconfr
