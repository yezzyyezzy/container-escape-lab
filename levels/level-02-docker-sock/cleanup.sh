#!/usr/bin/env bash
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
$DOCKER rm -f escape-lab-02 >/dev/null 2>&1 || true
${SUDO} rm -f "$(lab::flag_path 02)" || true
c_grn "第 2 关已清理。"
