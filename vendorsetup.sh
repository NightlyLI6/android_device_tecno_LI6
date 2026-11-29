#!/bin/bash

echo "- Applying Aperture Mediatek HFPS Mode Patch"
cd packages/apps/Aperture
if git log --oneline -1 | grep -q "HFPS Mode"; then
  echo "OK: Already patched"
else
  curl -s https://github.com/Nothing-2A/android_packages_apps_Aperture/commit/9509277efc852ad8bdcce204e0d9cfe104b6d190.patch | git am || {
    git am --abort >/dev/null 2>&1
    echo "ERROR: Patch is not applied! Maybe you'll have to adapt it to this specific rom source?"
  }
fi
cd ../../../
