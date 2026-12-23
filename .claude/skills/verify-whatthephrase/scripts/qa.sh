#!/bin/bash
# Play WhatThePhrase in a throwaway simulator with every real service off. Usage: qa.sh help
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; repo="$(cd "$here/../../../.." && pwd)"
state="${WTP_QA_DIR:-$HOME/.local/state/verify-whatthephrase}"
app=com.roguedeveloper.WhatThePhrase
die() { echo "qa.sh: $*" >&2; exit 1; }

usage() { cat <<'HELP'
qa.sh build                 build this checkout, once per version you want to play
qa.sh RUN up                create a simulator for RUN and install the last build (RUN: a short name you choose)
qa.sh RUN doctor            is this run safe and worth driving?
qa.sh RUN launch [ARGS]     start or restart the app, Firebase off. ARGS such as -timerDuration 10 override a saved setting
qa.sh RUN home | resume     send the app to the background, bring it back
qa.sh RUN stop | reset      stop the app | reinstall it with clean settings
qa.sh RUN ui                list what is on screen: type, label, value, id, position in points
qa.sh RUN tap LABEL | tapid ID | tapat X Y
qa.sh RUN type TEXT | backspace [TIMES]     keys go to the focused field
qa.sh RUN shot NAME         save a screenshot and print its path
qa.sh RUN saved             settings the app has saved
qa.sh RUN log               path of the app's console log
qa.sh RUN axe COMMAND ...   anything else axe can do: swipe, drag, touch, ...
qa.sh RUN down              delete the simulator. Evidence stays
HELP
}

build() {
  for tool in axe jq; do command -v $tool >/dev/null || die "needs $tool"; done
  local derived="$state/derived" log="$state/build.log" args upload
  mkdir -p "$state"
  mkdir "$state/build.lock" 2>/dev/null || die "another build is running (or died: rmdir $state/build.lock)"
  trap 'rmdir "$state/build.lock"' EXIT
  args=(-project "$repo/WhatThePhrase.xcodeproj" -scheme WhatThePhrase -derivedDataPath "$derived")
  # A build phase uploads debug symbols to the real Firebase project. Replace the uploader in our own copy.
  upload="$derived/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/run"
  [ -f "$upload" ] || xcodebuild -resolvePackageDependencies "${args[@]}" >"$log" 2>&1 || die "packages failed, see $log"
  chmod u+w "$upload"; printf '#!/bin/sh\n# qa-stub\nexit 0\n' >"$upload"
  xcodebuild build "${args[@]}" -configuration Debug -destination 'generic/platform=iOS Simulator' -skipPackageUpdates \
    ARCHS="$(uname -m)" CODE_SIGNING_ALLOWED=NO DEBUG_INFORMATION_FORMAT=dwarf >"$log" 2>&1 || die "build failed, see $log"
  grep -q qa-stub "$upload" || die "the symbol uploader came back during the build"
  rm -rf "$state/app"; mkdir "$state/app"
  cp -R "$derived/Build/Products/Debug-iphonesimulator/WhatThePhrase.app" "$state/app/"
  # Without its config Firebase cannot reach production. A launch that skips the dylib crashes and sends nothing.
  rm "$state/app/WhatThePhrase.app/GoogleService-Info.plist"
  xcrun --sdk iphonesimulator clang -dynamiclib -framework Foundation -target "$(uname -m)-apple-ios16.4-simulator" \
    -o "$state/app/nofirebase.dylib" "$here/nofirebase.m"
  { git -C "$repo" rev-parse --short HEAD; git -C "$repo" status --porcelain -- WhatThePhrase; } >"$state/app/version"
  echo "built $(tr '\n' ' ' <"$state/app/version")"
}

[ $# -gt 0 ] || { usage; exit 64; }
case $1 in help | -h | --help) usage; exit ;; build) build; exit ;; esac
[[ $1 =~ ^[a-z0-9-]+$ ]] && [ $# -ge 2 ] || { usage; exit 64; }
name=$1 cmd=$2; shift 2
run="$state/runs/$name" out="$state/evidence/$name"

if [ "$cmd" = up ]; then
  [ -d "$state/app" ] || die "run 'qa.sh build' first"
  [ ! -e "$run" ] || die "run $name exists. Use its simulator, or 'qa.sh $name down' if it is yours"
  [ ! -e "$out" ] || die "evidence for $name exists in $out. Pick a new name"
  mkdir -p "$run" "$out"; cp -R "$state/app/." "$run/"; cp "$run/version" "$out/version"
  # shellcheck disable=SC2086
  xcrun simctl create "verify-wtp-$name" "${WTP_QA_DEVICE:-iPhone 17}" ${WTP_QA_RUNTIME:-} 2>/dev/null >"$run/udid"
  u=$(cat "$run/udid"); xcrun simctl bootstatus "$u" -b >/dev/null
  xcrun simctl install "$u" "$run/WhatThePhrase.app"
  echo "ready: $(xcrun simctl list devices | grep "$u" | xargs), app $(head -1 "$run/version"). Next: launch, then doctor"
  exit
fi

[ -f "$run/udid" ] || die "no run called $name. Start with 'qa.sh $name up'"
u=$(cat "$run/udid")
pid() { xcrun simctl spawn "$u" launchctl list | awk -v a="$app" 'index($3, a) && $1 ~ /^[0-9]+$/ { print $1; exit }'; }
case $cmd in
  doctor)
    p=$(pid); [ -n "$p" ] || die "the app is not running. Use launch"
    [[ $(lsof -p "$p" 2>/dev/null) == *nofirebase.dylib* ]] || die "UNSAFE: started without the Firebase guard. Use launch"
    [ ! -e "$(xcrun simctl get_app_container "$u" $app app)/GoogleService-Info.plist" ] || die "UNSAFE: Firebase config is installed"
    [ -z "$(lsof -a -i -p "$p" 2>/dev/null)" ] || die "UNSAFE: the app has a network connection open"
    [ -n "$("$0" "$name" ui)" ] || die "the app runs but shows nothing. Look at a screenshot"
    echo "ok: app $(head -1 "$run/version") pid $p, Firebase off, no network, evidence in $out" ;;
  launch)
    xcrun simctl terminate "$u" $app 2>/dev/null || true
    SIMCTL_CHILD_DYLD_INSERT_LIBRARIES="$run/nofirebase.dylib" \
      nohup xcrun simctl launch --console-pty "$u" $app "$@" >>"$out/app.log" 2>&1 </dev/null &
    for _ in $(seq 40); do
      if [[ $("$0" "$name" ui 2>/dev/null) == *id=settingsButton* ]]; then sleep 1; echo launched; exit; fi
      sleep 0.5
    done
    die "no home screen after 20 s, see $out/app.log" ;;
  home) axe button home --udid "$u" ;;
  resume) [ -n "$(pid)" ] || die "the app is no longer running, so this would be a fresh start. Use launch"
    xcrun simctl launch "$u" $app ;;
  stop) xcrun simctl terminate "$u" $app ;;
  reset) xcrun simctl terminate "$u" $app 2>/dev/null || true
    xcrun simctl uninstall "$u" $app; xcrun simctl install "$u" "$run/WhatThePhrase.app" ;;
  ui) axe describe-ui --minimal-keys --udid "$u" | jq -r '.. | objects
      | select(.type? != null and (.AXLabel != null or .AXValue != null or .AXUniqueId != null))
      | "\(.type) | label=\(.AXLabel // "-") | value=\(.AXValue // "-") | id=\(.AXUniqueId // "-") | x=\(.frame.x|floor) y=\(.frame.y|floor) w=\(.frame.width|floor) h=\(.frame.height|floor)"' ;;
  tap) axe tap --label "$1" --wait-timeout 5 --udid "$u" ;;
  tapid) axe tap --id "$1" --wait-timeout 5 --udid "$u" ;;
  tapat) axe tap -x "$1" -y "$2" --udid "$u" ;;
  type) printf %s "$1" | axe type --stdin --udid "$u" ;;   # stdin, so text may start with a dash
  backspace) for _ in $(seq "${1:-1}"); do axe key 42 --udid "$u" >/dev/null; done ;;
  shot) xcrun simctl io "$u" screenshot "$out/$1.png" >/dev/null 2>&1; echo "$out/$1.png" ;;
  saved) # ask the simulator's settings service, because the file on disk lags behind
    xcrun simctl spawn "$u" defaults read "$(xcrun simctl get_app_container "$u" $app data)/Library/Preferences/$app" 2>/dev/null ||
      echo "nothing saved yet, the app uses its defaults" ;;
  log) echo "$out/app.log" ;;
  axe) c=$1; shift; axe "$c" "$@" --udid "$u" ;;
  down) xcrun simctl shutdown "$u" 2>/dev/null || true
    xcrun simctl delete "$u"; rm -rf "$run"; echo "simulator deleted, evidence in $out" ;;
  *) usage; exit 64 ;;
esac
