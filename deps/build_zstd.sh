#!/bin/bash
set -euo pipefail

OPT_SPEED=

source build-deps

if [[ ! -d zstd ]]
then
	if [[ ! -d basis_universal ]]
	then
		download_source BinomialLLC/basis_universal v2_50 basis_universal
	fi

	cp -r basis_universal/zstd zstd
fi

cp zstd/zstd*.h ../include

TO_BUILD="$TO_BUILD WASM"

do_clang zstd "" zstd/zstd.c
