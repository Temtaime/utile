#!/bin/bash
set -euo pipefail; trap 'echo "$0 at line $LINENO: exit code is $?" >&2' ERR

OPT_SPEED=
DISABLE_LTO=
NAME=curl-impersonate

make_postprocess()
{
	local DIR=$1; shift
	local NAME=$1; shift
	local TARGET=$1; shift

	local ZLIB_NAME OUT_NAME

	if [[ $TARGET == WIN ]] # we already have zlib
	then
		ZLIB_NAME=zlib\*
	else
		ZLIB_NAME=libz.\*
	fi

	OUT_NAME=$(realpath $NAME)
	OUT_NAME=$(cygpath -w $OUT_NAME)

	(
		cd $DIR

		local LIBS_DIR=deps/install/lib
		local EXT=$(make_lib_ext $TARGET)

		if [[ $TARGET == WIN ]]
		then
			find $INCLUDE_DIR/curl -mindepth 1 -delete
			cp deps/src/curl/include/curl/*.h $INCLUDE_DIR/curl
		fi

		find $LIBS_DIR -maxdepth 1 -name "$ZLIB_NAME" -delete

		llvm-ar -M <<- EOF
			CREATE $OUT_NAME
				$(find $LIBS_DIR -maxdepth 1 -name \*.$EXT -exec echo ADDLIB {} \;)
				ADDLIB deps/build/curl/lib/libcurl-impersonate.$EXT
				SAVE
			END
		EOF
	)
}

source compiler

if [[ ! -d $NAME ]]
then
	REPO=https://api.github.com/repos/lexiforest/curl-impersonate/releases/latest
	URL=$(wget -qO- $REPO | jq -er .tarball_url)

	mkdir -p $NAME
	wget -qO- $URL | tar xzf - -C $NAME --strip-components=1

	patch -d $NAME -p1 < ../fixes/curl.patch
fi

do_cmake $NAME $NAME -D USE_LIBIDN2=OFF
