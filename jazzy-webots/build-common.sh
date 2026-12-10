build_webots_image() {
    local context="$1"
    shift

    local argument push=false
    for argument in "$@"; do
        case "$argument" in
            --push|--push=1|--push=t|--push=T|--push=true|--push=True|--push=TRUE) push=true ;;
            --push=0|--push=f|--push=F|--push=false|--push=False|--push=FALSE) push=false ;;
        esac
    done

    # Keep published parent images available for the next local build.
    if [[ "$push" == true ]]; then
        set -- "$@" --load
    fi

    docker build "$@" "$context"
}
