#!/usr/bin/env sh
set -e
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
MIRROR=https://github.com/juicedata/juicefs/releases/download

dl()
{
    local ver=$1
    local lhashes=$2
    local os=$3
    local arch=$4
    local archive_type=${5:-tar.gz}
    local platform="${os}-${arch}"
    # https://github.com/juicedata/juicefs/releases/download/v1.1.2/juicefs-1.1.2-linux-amd64.tar.gz
    local file="juicefs-${ver}-${platform}.${archive_type}"
    local url="${MIRROR}/v${ver}/${file}"
    local sum
    sum=$(awk -v f="$file" '$2 == f {print $1}' "$lhashes")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'
    then
        echo "bad or missing checksum for $url: '$sum'" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    local ver=$1

    local lhashes="${DIR}/juicefs-checksums-${ver}.txt"

    # https://github.com/juicedata/juicefs/releases/download/v1.1.2/checksums.txt
    local url="${MIRROR}/v${ver}/checksums.txt"

    curl -fsSL --proto '=https' --tlsv1.2 -o "$lhashes" "$url"

    printf "  # %s\n" $url
    printf "  '%s':\n" $ver
    dl $ver $lhashes darwin amd64
    dl $ver $lhashes darwin arm64
    dl $ver $lhashes linux amd64
    dl $ver $lhashes linux arm64
    dl $ver $lhashes windows amd64
}

dl_ver ${1:-1.4.2}
