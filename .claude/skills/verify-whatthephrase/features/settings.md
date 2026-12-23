# Settings

The player chooses teams or a single score, how long a round lasts, and Kids Mode. Settings are kept after the app closes.

## Sub-features

- Play As Teams, on by default
- Game duration in seconds, 60 by default. A round lasts 1 to 3600 seconds
- Reset to Default Settings: teams on, 60 seconds, Kids Mode off, difficulty Medium
- Kids Mode and its difficulty, covered in [words-and-kids-mode.md](words-and-kids-mode.md)

## How to get to it (user POV)

- Tap the gear at the top right of the home screen. The sheet is titled Options.
- Leave with Done, or by swiping the sheet down.

## Driving it with qa.sh

Preconditions: `reset` then `launch`, so the defaults apply.

1. `tapid settingsButton`. The duration field shows 60 and Play As Teams is on.
2. Tap the right end of the duration field with `tapat`, so the cursor lands after the number. It has no label or id, so take its position from `ui` (the only TextField). `backspace 4`, `type 90`, `tap Done`, which closes the sheet. Open a category: the clock shows 01:30.
3. Open settings again. The field shows 90 and `saved` has `timerDuration` 90.
4. `stop`, `launch`, open settings. The value is still there.
5. Type a number above 3600. The field, `saved` and the next clock agree on 3600, shown as 60:00.
6. `tapid playAsTeamsToggle`. The game shows Correct and one score in place of the two team buttons.
7. `tap "Reset to Default Settings"`. Every setting is back to its default, on screen and in `saved`.

## Gotchas

- The number pad has no Return key.
- `backspace` deletes to the left of the cursor. Check the field with `ui` after it, because a tap can place the cursor in the middle.
- `saved` lists only settings that were changed at least once.
