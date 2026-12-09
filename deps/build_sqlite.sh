#!/bin/bash
set -euo pipefail; trap 'echo "$0 at line $LINENO: exit code is $?" >&2' ERR

DISABLE_LTO=

source compiler

if [[ ! -d sqlite ]]
then
	SITE=https://www.sqlite.org
	ARCHIVE=$(wget -qO- $SITE/download.html | awk -F, '$1 == "PRODUCT" && $3 ~ /sqlite-autoconf-[0-9]+\.tar\.gz$/ { print $3; found = 1 } END { if (!found) exit 1 }')

	mkdir -p sqlite
	wget -qO- $SITE/$ARCHIVE | tar xzf - -C sqlite --strip-components=1 --wildcards \*/sqlite3.c \*/sqlite3.h
fi

cp sqlite/sqlite3.h $INCLUDE_DIR
do_clang sqlite "-DUTILE_BUILD -I sqlite" ../import_c/utile_sqlite.c
