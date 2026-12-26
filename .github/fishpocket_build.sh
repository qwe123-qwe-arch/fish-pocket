#!/usr/bin/env bash
set -euo pipefail

# Select the Xcode 27 toolchain when this runs on an xcode-27 image.
for x in /Applications/Xcode_27.2.app /Applications/Xcode_27.3.app /Applications/Xcode_27.1.app /Applications/Xcode_27.0.app; do
  if [ -d "$x" ]; then
    sudo xcode-select -s "$x/Contents/Developer"
    break
  fi
done
xcodebuild -version

# Remove iOS 27-only SwiftUI APIs missing from iOS 27.0 beta 1.
python3 .github/patch_ios27.py
! grep -q 'toolbarMinimizationBehavior' app/DshIOS/Views/Theme.swift
! grep -q 'isDynamicIslandLimitedInWidth' app/LiveActivity/DshLiveActivity.swift
! grep -q 'reservedRegions' app/DshIOS/Views/Theme.swift

# Fetch/build the engine, dependencies, Xcode project.
export CI_BUILD_NUMBER=142
bash app/ci_scripts/ci_post_clone.sh

cd app
mkdir -p build
export FISH_POCKET_CONTENT_PRODUCER='Fish Pocket'
set -o pipefail
xcodebuild -project DshIOS.xcodeproj -scheme DshIOS -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build/DerivedData -skipPackagePluginValidation \
  MARKETING_VERSION=1.2.6 CURRENT_PROJECT_VERSION=142 \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  SWIFT_COMPILATION_MODE=singlefile SWIFT_ENABLE_BATCH_MODE=NO DEBUG_INFORMATION_FORMAT=dwarf \
  OTHER_SWIFT_FLAGS='$(inherited) -Xfrontend -solver-expression-time-threshold=120000' \
  build 2>&1 | tee build/build.log

exec >> build/build.log 2>&1
set -x

app_path="$(find build/DerivedData/Build/Products -maxdepth 2 -type d -name 'DshIOS.app' | head -1)"
test -d "$app_path"
echo "APP=$app_path"
rm -rf build/ipa
mkdir -p build/ipa/Payload
cp -R "$app_path" build/ipa/Payload/DshIOS.app
test -f build/ipa/Payload/DshIOS.app/DshIOS
test -f build/ipa/Payload/DshIOS.app/Info.plist
if grep -a -q 'toolbarMinimizationBehavior' build/ipa/Payload/DshIOS.app/DshIOS; then
  echo "SYMBOL_CHECK=PRESENT"
else
  echo "SYMBOL_CHECK=ABSENT"
fi
plutil -p build/ipa/Payload/DshIOS.app/Info.plist | grep -E 'CFBundleIdentifier|CFBundleShortVersionString|CFBundleVersion|MinimumOSVersion' || true
(cd build/ipa && /usr/bin/ditto -c -k --sequesterRsrc --keepParent Payload "../FishPocket-1.2.6-ios27fix-unsigned.ipa")
cd build
shasum -a 256 FishPocket-1.2.6-ios27fix-unsigned.ipa | tee FishPocket-1.2.6-ios27fix-unsigned.ipa.sha256
ls -lh FishPocket-1.2.6-ios27fix-unsigned.ipa
echo "PACKAGE_OK"
