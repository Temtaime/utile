#!/bin/bash
set -euo pipefail; trap 'echo "$0 at line $LINENO: exit code is $?" >&2' ERR

OPT_SPEED=

source build-deps

if [[ ! -d microhttpd ]]
then
	mkdir -p microhttpd
	wget -qO- https://ftp.gnu.org/gnu/libmicrohttpd/libmicrohttpd-latest.tar.gz | tar xzf - -C microhttpd --strip-components=1
fi

SRC_DIR=$(realpath microhttpd)
OUT_DIR=$(realpath $LIB_DIR)
CFLAGS="$OPT_FLAGS $OPT_RELEASE"
CONFIGURE_FLAGS=(
	--build=x86_64-w64-mingw32
	--disable-https --disable-messages --disable-examples
	--disable-tools --disable-curl --disable-doc
	--disable-shared --disable-thread-names
)
export AR=llvm-ar NM=llvm-nm RANLIB=llvm-ranlib

build()
{
	local DIR=$1; shift
	local HOST=$1; shift
	local DST=$1; shift

	mkdir -p $DIR
	(
		cd $DIR
		bash $SRC_DIR/configure --host=$HOST "${CONFIGURE_FLAGS[@]}"
		make -C src/microhttpd libmicrohttpd.la "$@"
		cp src/microhttpd/.libs/${DST##*/} $DST
	)
}

CC="clang -fuse-ld=lld" \
LD=lld-link \
CFLAGS="$CFLAGS $OPT_x86_64" \
mhd_cv_size_timeval_tv_sec=4 \
	build microhttpd-build-win x86_64-w64-mingw32 $OUT_DIR/microhttpd.lib MHD_DLL_RES_LO= am__DEPENDENCIES_2=

for ARCH in x86_64 aarch64
do
	SYSROOT=$LINUX_SYSROOT/$ARCH
	RESOURCE_DIR=$SYSROOT/usr/lib/llvm$CLANG_VER/lib/clang/$CLANG_VER
	OPT=OPT_$ARCH
	DST=$OUT_DIR
	if [[ $ARCH == aarch64 ]]
	then
		DST=$DST/aarch64
	fi

	CC="clang --target=$ARCH-alpine-linux-musl --sysroot=$SYSROOT -fuse-ld=lld" \
	LD=ld.lld \
	CFLAGS="$CFLAGS ${!OPT}" \
	LDFLAGS="-static --rtlib=compiler-rt --unwindlib=libunwind -resource-dir=$RESOURCE_DIR" \
	PKG_CONFIG_SYSROOT_DIR=$SYSROOT \
	PKG_CONFIG_LIBDIR=$SYSROOT/usr/lib/pkgconfig \
		build microhttpd-build-$ARCH $ARCH-alpine-linux-musl $DST/libmicrohttpd.a
done

cp microhttpd/src/include/microhttpd.h $INCLUDE_DIR
