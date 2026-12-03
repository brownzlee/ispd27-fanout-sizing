#!/bin/bash
set -euo pipefail
export ENTRY="$(cd "$(dirname "$0")" && pwd)"
inputs=$1
export PLATFORM_DIR=$2
tmpdir=$(mktemp -d)
trap 'rm -rf -- "$tmpdir"' EXIT
name=$(basename "$inputs")
if [[ "$name" == scan ]]; then name="$(basename "$(dirname "$inputs")")_scan"; fi
mkdir -p "$3"
export OUTPUT_DEF="${OUTPUT_DEF:-$3/$name.def}" OUTPUT_VERILOG="${OUTPUT_VERILOG:-$3/$name.v}"
export MCMM_CONFIG="${MCMM_CONFIG:-$inputs/mcmm.tcl}" TECH_LEF="${TECH_LEF:-$2/lef/asap7_tech_1x_201209.lef}"
export SIZED_DEF="$tmpdir/sized.def" OBS="$tmpdir/observations.tsv" PLAN="$tmpdir/plan.tsv"
python3 "$ENTRY/size.py" "$inputs" "$2" "$SIZED_DEF" "$tmpdir/sized.v"
"${OPENROAD_EXE:-openroad}" -no_init -exit "$ENTRY/repair.tcl"
