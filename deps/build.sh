#!/bin/bash
set -euo pipefail; trap 'echo "$0 at line $LINENO: exit code is $?" >&2' ERR

cd $(realpath "${0%/*}")

rm -rf sources
mkdir -p sources

for p in ./build_*.sh
do
	bash $p
done
