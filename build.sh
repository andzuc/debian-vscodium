#!/bin/bash
CODIUM_VERSION="${1:-$(bin/getVersion)}"
BASEFROM="${2:-andzuc/debian-base}"

echo CODIUM_VERSION: "${CODIUM_VERSION}"
echo BASEFROM: "${BASEFROM}"

tar -C context -cf - . \
    |docker build \
	    --build-arg "BASEFROM=${BASEFROM}" \
	    --build-arg "CODIUM_VERSION=${CODIUM_VERSION}" \
	    --progress=plain \
	    -t "andzuc/debian-vscodium:${CODIUM_VERSION}" \
	    -
