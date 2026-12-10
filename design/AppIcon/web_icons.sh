#!/usr/bin/env bash
# Renders the site icons from make_icon.swift (the XUsAll ring family, design "democracy").
#   design/AppIcon/web_icons.sh
set -euo pipefail
cd "$(dirname "$0")"
swift make_icon.swift ../../app/icon.png light democracy 512        # favicon + manifest icon
swift make_icon.swift ../../app/apple-icon.png light democracy 180  # iOS home-screen icon
echo done
