---
name: verify-whatthephrase
description: Play the WhatThePhrase iOS app in a throwaway simulator the way a player would, and prove what works with screenshots and logs. Use before a release, after a batch of fixes is accepted, or when a change to a screen, the round timer, the settings or the word lists needs checking in the running app.
---

# Verify WhatThePhrase

You play the app and report what really happened. You change no source code and no git state, and you fix nothing.

Every command goes through one script. Set a short name for your run and use it throughout:

```sh
qa=.claude/skills/verify-whatthephrase/scripts/qa.sh   # from the repo root
$qa help
```

For a shorter command use a function, `q() { $qa RUN "$@"; }`. A variable holding both words fails in zsh.

Each run gets its own simulator, so several testers can play side by side. Never touch a simulator or a run that isn't yours.

## Must stay off

- **Firebase Analytics and Crashlytics.** They are the production project of a released app. Start the app only with `launch`. Never tap its icon after it stopped, and never use plain `simctl launch`: the test copy has no Firebase config, so it crashes at once. That crash is the guard working, not a bug.
- **The debug symbol upload.** A normal Xcode build sends symbols to Firebase. `build` replaces the uploader in its own copy.
- **TestFlight and the App Store.** Run no fastlane lane.

## Launch

```sh
$qa build        # once per version, about 30 seconds
$qa RUN up       # about a minute
$qa RUN launch   # returns when the home screen is up
```

Only one build can run at a time. With several testers, one person builds and the others start at `up`. `WTP_QA_DEVICE` and `WTP_QA_RUNTIME` choose another iPhone or iOS version for `up`.

## Doctor

`$qa RUN doctor` checks that the app runs, shows a screen, has Firebase off and has no network connection. Run it after the first `launch` and whenever something looks odd. If it says UNSAFE, stop the app and relaunch before anything else.

## Drive

Read the [feature map](features/README.md) and work through the files your task covers. For a release, cover all of them. The feature files leave out `$qa RUN` in front of each command.

- `ui` lists what is on screen. `tap LABEL` and `tapid ID` are steadier than coordinates.
- While a sheet is open, the home screen's elements stay in the list behind it. If a label appears twice, use `tapat`.
- Sheets slide in. Wait a second after opening one, or the next tap is lost.
- Positions are in points, as `ui` prints them. A screenshot has three pixels to a point.
- To close a sheet with a swipe, drag its top edge down: `axe swipe --start-x 200 --start-y 105 --end-x 200 --end-y 800` for Options and How To Play, `--start-y 150` for a game.
- The iPhone app is portrait only. It rotates on an iPad: `WTP_QA_DEVICE="iPad Pro 11-inch (M5)"`.
- Each switch is listed twice. Use the one with an id.
- Tool calls take time. Put timing-sensitive steps in one shell command and measure with `date +%s`.
- `launch -timerDuration 10` gives short rounds when the duration is not what you are checking. It overrides the saved setting until the next launch, so never use it to check settings.

### Free play

The map only covers what someone thought of. After it, spend about 10 minutes as an impatient player: fast taps, odd order, scrolling, sheets swiped half away, the app left and reopened mid-round. For every control that takes input, try the normal value, nothing at all, half an edit, the smallest, the largest and nonsense. After each one compare three things: what the screen shows, what `saved` says, and what the next round does.

## Evidence

Screenshots, the app log and the app version are in `~/.local/state/verify-whatthephrase/evidence/RUN/`. Write your report there as `report.md`.

- Use the path a player uses. A setting changed any other way proves nothing about the settings screen.
- Capture the action and the state after it. Look at the screenshot, since a label can be right while the screen is wrong.
- Give a number, a log line or a screenshot for each check.
- When a check fails, repeat it from a clean `launch` and say whether the app or the tool was at fault.
- What you can't observe is UNTESTED: sound, a real phone's auto-lock, haptics. Don't infer a pass from the source.

The report has three parts:

1. A table: check, PASS, FAIL or UNTESTED, evidence.
2. Problems: exact steps, expected, actual, how often, screenshot, and whether a player would care. Keep cosmetic ones apart.
3. What you skipped.

A problem becomes a ticket with its own test, and the fix is judged by that test. Your report never accepts or rejects a fix.

## Cleanup

`$qa RUN down` deletes the simulator that `up` created and keeps the evidence. Run it after a failed run too.

## Helpers

`scripts/qa.sh` is the only entry point. `scripts/nofirebase.m` is the small library `launch` loads to keep Firebase off. The script needs Xcode, [`axe`](https://github.com/cameroncooke/AXe) and `jq`.

When a screen or a label changes, update the matching file in `features/` in the same pull request.
