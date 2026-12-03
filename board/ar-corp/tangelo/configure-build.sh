#!/bin/bash
#
# Configure a build with the root password supplied from the environment,
# so it never has to be committed to the (public) defconfig.
#
# Usage: ROOT_PW=... board/ar-corp/tangelo/configure-build.sh [defconfig] [output-dir]
#   defconfig   defaults to tangelo_defconfig
#   output-dir  optional; passed to make as O=
#
# Then run "make" (with the same O= if given).
#
# Jenkins (Secret Text credential with ID "tangelo-root-pw"):
#
#   withCredentials([string(credentialsId: 'tangelo-root-pw', variable: 'ROOT_PW')]) {
#       sh 'board/ar-corp/tangelo/configure-build.sh tangelo_defconfig'
#   }
#   sh 'make'

set -e

DEFCONFIG="${1:-tangelo_defconfig}"
OUTDIR="$2"

if [ -z "$ROOT_PW" ]; then
	echo "ERROR: ROOT_PW is not set; refusing to build an image with no root password" >&2
	exit 1
fi

cd "$(dirname "$0")/../../.."

if [ -n "$OUTDIR" ]; then
	MAKE_O="O=$OUTDIR"
	CONFIG="$OUTDIR/.config"
else
	MAKE_O=
	CONFIG=.config
fi

# .config is included by make, so each '$' must be doubled or make will
# expand it as a variable (see BR2_TARGET_GENERIC_ROOT_PASSWD help).
# This also allows ROOT_PW to be a pre-hashed "$6$salt$..." value.
PW_ESCAPED="${ROOT_PW//\$/\$\$}"

make $MAKE_O "$DEFCONFIG"
./utils/config --file "$CONFIG" --set-str BR2_TARGET_GENERIC_ROOT_PASSWD "$PW_ESCAPED"
make $MAKE_O olddefconfig

# Confirm the value made it into the config without printing it.
grep -q '^BR2_TARGET_GENERIC_ROOT_PASSWD=".\+"' "$CONFIG" || {
	echo "ERROR: root password not set in $CONFIG" >&2
	exit 1
}
echo "Configured $DEFCONFIG with root password from ROOT_PW"
