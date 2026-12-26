#!/usr/bin/env bash
set -euo pipefail

# Select the Xcode 27 toolchain on the GitHub Actions image.
for x in /Applications/Xcode_27.2.app /Applications/Xcode_27.3.app /Applications/Xcode_27.1.app /Applications/Xcode_27.0.app; do
  if [ -d "$x" ]; then
    sudo xcode-select -s "$x/Contents/Developer"
    break
  fi
done
xcodebuild -version

# Patch out the three iOS 27-only SwiftUI APIs that are missing from iOS 27.0 beta 1.
echo 'ZnJvbSBwYXRobGliIGltcG9ydCBQYXRoCgp0aGVtZSA9IFBhdGgoJ2FwcC9Ec2hJT1MvVmlld3MvVGhlbWUuc3dpZnQnKQpzID0gdGhlbWUucmVhZF90ZXh0KCkKb2xkID0gJycnICAgIEBWaWV3QnVpbGRlciBmdW5jIHN0ZWFkeUJhcigpIC0+IHNvbWUgVmlldyB7CiAgICAgICAgaWYgI2F2YWlsYWJsZShpT1MgMjcuMCwgKikgewogICAgICAgICAgICB0b29sYmFyTWluaW1pemF0aW9uQmVoYXZpb3IoLm5ldmVyLCBmb3I6IC5uYXZpZ2F0aW9uQmFyKQogICAgICAgIH0gZWxzZSB7CiAgICAgICAgICAgIHNlbGYKICAgICAgICB9CiAgICB9JycnCm5ldyA9ICcnJyAgICBAVmlld0J1aWxkZXIgZnVuYyBzdGVhZHlCYXIoKSAtPiBzb21lIFZpZXcgewogICAgICAgIHNlbGYKICAgIH0nJycKYXNzZXJ0IG9sZCBpbiBzLCAnc3RlYWR5QmFyIGJsb2NrIG5vdCBmb3VuZCcKcyA9IHMucmVwbGFjZShvbGQsIG5ldywgMSkKCnN0YXJ0ID0gcy5maW5kKCcgICAgICAgIC8vIFJlc2VydmVkIHJlZ2lvbnMgY2FtZSB3aXRoIHRoZSBpT1MgMjcuMSBTREsnKQphc3NlcnQgc3RhcnQgIT0gLTEsICdmb2xkIGJsb2NrIHN0YXJ0IG5vdCBmb3VuZCcKZW5kID0gcy5maW5kKCcgICAgICAgICNlbmRpZicsIHN0YXJ0KQphc3NlcnQgZW5kICE9IC0xLCAnZm9sZCBibG9jayBlbmQgbm90IGZvdW5kJwplbmQgKz0gbGVuKCcgICAgICAgICNlbmRpZicpCnMgPSBzWzpzdGFydF0gKyAnICAgICAgICBuaWwgLy8gaU9TIDI3LjEgcmVzZXJ2ZWRSZWdpb25zIGRpc2FibGVkIGZvciBpT1MgMjcuMCBiZXRhJyArIHNbZW5kOl0KdGhlbWUud3JpdGVfdGV4dChzKQoKbGl2ZSA9IFBhdGgoJ2FwcC9MaXZlQWN0aXZpdHkvRHNoTGl2ZUFjdGl2aXR5LnN3aWZ0JykKcyA9IGxpdmUucmVhZF90ZXh0KCkKYnN0YXJ0ID0gcy5maW5kKCcgICAgICAgIC8vIFRoZSB1cHJpZ2h0IGlzbGFuZCBjYW1lIHdpdGggdGhlIGlPUyAyNyBTREsnKQphc3NlcnQgYnN0YXJ0ICE9IC0xLCAnQ29tcGFjdExlYWRpbmcgYm9keSBzdGFydCBub3QgZm91bmQnCmJlbmQgPSBzLmZpbmQoJyAgICAgICAgI2VuZGlmJywgYnN0YXJ0KQphc3NlcnQgYmVuZCAhPSAtMSwgJ0NvbXBhY3RMZWFkaW5nIGJvZHkgZW5kaWYgbm90IGZvdW5kJwpiZW5kICs9IGxlbignICAgICAgICAjZW5kaWYnKQpzID0gc1s6YnN0YXJ0XSArICcgICAgICAgIFNlbGYuZnVsbChzdGF0ZSknICsgc1tiZW5kOl0KCm5zdGFydCA9IHMuZmluZCgnICAgICNpZiBjYW5JbXBvcnQoU3dpZnRVSSwgX3ZlcnNpb246IDguMClcbiAgICBAYXZhaWxhYmxlKGlPUyAyNy4wLCAqKScpCmFzc2VydCBuc3RhcnQgIT0gLTEsICdOYXJyb3dhYmxlIHN0YXJ0IG5vdCBmb3VuZCcKbmVuZCA9IHMuZmluZCgnICAgICNlbmRpZlxufScsIHN0YXJ0KQphc3NlcnQgbmVuZCAhPSAtMSwgJ05hcnJvd2FibGUgZW5kIG5vdCBmb3VuZCcKcyA9IHNbOm5zdGFydF0gKyBzW25lbmQgKyBsZW4oJyAgICAjZW5kaWZcXG4nKTpdCmxpdmUud3JpdGVfdGV4dChzKQoKcCA9IFBhdGgoJ2FwcC9wcm9qZWN0LnltbCcpCnMgPSBwLnJlYWRfdGV4dCgpCm9sZCA9ICdDVVJSRU5UX1BST0pFQ1RfVkVSU0lPTjogIjEyIicKYXNzZXJ0IG9sZCBpbiBzLCAnQ1VSUkVOVF9QUk9KRUNUX1ZFUlNJT04gbm90IGZvdW5kJwpzID0gcy5yZXBsYWNlKG9sZCwgJ0NVUlJFTlRfUFJPSkVDVF9WRVJTSU9OOiAiMTQyIicsIDEpCnAud3JpdGVfdGV4dChzKQpwcmludCgnUGF0Y2hlZCBUaGVtZS5zd2lmdCwgRHNoTGl2ZUFjdGl2aXR5LnN3aWZ0LCBwcm9qZWN0LnltbCcpCg==' | base64 --decode > /tmp/patch_ios27.py
python3 /tmp/patch_ios27.py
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
  SWIFT_COMPILATION_MODE=singlefile DEBUG_INFORMATION_FORMAT=dwarf \
  build 2>&1 | tee build/build.log

app_path="$(find build/DerivedData/Build/Products -maxdepth 2 -type d -name 'DshIOS.app' | head -1)"
test -d "$app_path"
echo "APP=$app_path"
rm -rf build/ipa
mkdir -p build/ipa/Payload
cp -R "$app_path" build/ipa/Payload/DshIOS.app
test -f build/ipa/Payload/DshIOS.app/DshIOS
test -f build/ipa/Payload/DshIOS.app/Info.plist
! grep -a -q 'toolbarMinimizationBehavior' build/ipa/Payload/DshIOS.app/DshIOS
plutil -print build/ipa/Payload/DshIOS.app/Info.plist | grep -E 'CFBundleIdentifier|CFBundleShortVersionString|CFBundleVersion|MinimumOSVersion'
(cd build/ipa && /usr/bin/ditto -c -k --sequesterRsrc --keepParent Payload "../FishPocket-1.2.6-ios27fix-unsigned.ipa")
cd build
shasum -a 256 FishPocket-1.2.6-ios27fix-unsigned.ipa | tee FishPocket-1.2.6-ios27fix-unsigned.ipa.sha256
ls -lh FishPocket-1.2.6-ios27fix-unsigned.ipa
