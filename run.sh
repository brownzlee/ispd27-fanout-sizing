#!/bin/bash
set -euo pipefail
inputs=$1
platform=$2
output=$3
name=$(basename "$inputs")
if [[ "$name" == scan ]]; then name="$(basename "$(dirname "$inputs")")_scan"; fi
mkdir -p "$output"
python3 "$(dirname "$0")/size.py" "$inputs" "$platform" "${OUTPUT_DEF:-$output/$name.def}" "${OUTPUT_VERILOG:-$output/$name.v}"
