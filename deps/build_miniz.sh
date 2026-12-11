#!/bin/bash
set -euo pipefail; trap 'echo "$0 at line $LINENO: exit code is $?" >&2' ERR

OPT_SPEED=

source build-deps

if [[ ! -d miniz ]]
then
	REPO=https://api.github.com/repos/richgel999/miniz/releases/latest
	URL=$(wget -qO- $REPO | jq -er '.assets[] | select(.name | test("^miniz-.*\\.zip$")) | .browser_download_url')

	mkdir -p miniz
	wget -qO miniz.zip $URL
	unzip -j miniz.zip miniz.c miniz.h -d miniz
	rm miniz.zip
fi

cp miniz/miniz.h $INCLUDE_DIR
do_clang miniz "-DMINIZ_NO_ZLIB_APIS -DMINIZ_NO_ZLIB_COMPATIBLE_NAMES" miniz/miniz.c
