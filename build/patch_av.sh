#!/bin/bash
set -u
cd /root/trx-arm-bundle/lib
for f in *.so*; do
  if aarch64-linux-gnu-readelf -d "$f" 2>/dev/null | grep -q librsvg; then
    echo "NEEDED:$f"
  fi
done
echo "==="
for f in *.so*; do
  if strings "$f" | grep -q '^librsvg-2\.so\.2$'; then
    echo "STR:$f"
  fi
done
