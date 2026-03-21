#!/bin/bash
PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
exec bash "$PLUGIN_ROOT/hooks/$1"
