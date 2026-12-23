# Settings

The player chooses teams or a single score, how long a round lasts, and Kids Mode. Settings are kept after the app closes.

## Sub-features

- Play As Teams, on by default
- Game duration in seconds, 60 by default. A round lasts 1 to 3600 seconds. An edit is saved when the player leaves the field or the sheet. An empty field or 0 keeps the last saved length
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
5. Empty the field and `tap Done`. Opened again it still shows 90, and `saved` agrees. Do the same with 0, and once more leaving by swiping the sheet down.
6. Type a number above 3600 and `tap Done`. Opened again the field shows 3600, and the next clock shows 60:00.
7. Type 5, then `tap "Reset to Default Settings"` without leaving the field. It shows 60, and stays 60 after Done.
8. `tapid playAsTeamsToggle`. The game shows Correct and one score in place of the two team buttons.
9. `tap "Reset to Default Settings"`. Every setting is back to its default, on screen and in `saved`.

## Gotchas

- The number pad has no Return key.
- `backspace 4` clears up to four digits. Use a larger number after a longer entry.
- A number with about 20 digits or more is ignored, not capped. The app can't read it as a number, and no player means it.
- An edit is lost if the app is closed while the cursor is still in the field.
- `backspace` deletes to the left of the cursor. Check the field with `ui` after it, because a tap can place the cursor in the middle.
- `saved` lists only settings that were changed at least once.
