#!/usr/bin/env bash
set -euo pipefail

HTTP_LEAKS=$(grep -rl "package:http" lib/ | grep -v -e "core/api" -e "_repository.dart" || true)
MATERIAL_LEAKS=$(grep -rl "package:flutter/material" lib/ | grep -e "_model.dart" -e "_repository.dart" -e "core/api" || true)

if [ -n "$HTTP_LEAKS" ]; then
  echo "$HTTP_LEAKS"
fi
if [ -n "$MATERIAL_LEAKS" ]; then
  echo "$MATERIAL_LEAKS"
fi
if [ -n "$HTTP_LEAKS" ] || [ -n "$MATERIAL_LEAKS" ]; then
  exit 1
fi
