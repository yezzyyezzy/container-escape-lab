#!/usr/bin/env bash
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
if [ $# -lt 1 ]; then echo "用法：bash check.sh 'FLAG{...}'"; exit 2; fi
lab::check_flag 01 "$1"
