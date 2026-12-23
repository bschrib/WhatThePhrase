# Play a round

The player picks a category, taps Start, and guesses words until the clock reaches zero. The buzzer sounds and the app shows who won.

## Sub-features

- A clock in minutes and seconds that follows real time
- One word at a time, with Pass for a new one
- Scores for Team 1 and Team 2, or a single score when teams are off
- Stop, which ends the round early and shows the result

## How to get to it (user POV)

- Tap a category on the home screen. The game opens as a sheet.
- Leave with "Go Back To Categories" at the bottom, or by swiping the sheet down.

## Driving it with qa.sh

Preconditions: `launch`, on the home screen, saved duration known (`saved`).

1. `tap "Places & Spaces"`. The clock shows the full duration and the word card says TAP TO START.
2. `tap Start`, then `ui`. A word is shown, the button says Stop, and the log has a matching "Selected word" line.
3. `tap "Team 1"`. Team 1's score goes up by one and the word changes. `tap Pass` changes the word and no score.
4. Let the clock run out. The time from Start to "Time's Up!" matches the duration to within about a second, and the message names the right winner.
5. `tap OK`, then Start again. Scores are back to zero.
6. During a round, scroll slowly past the deadline: `axe swipe` upwards from the middle of the screen with `--duration 8`. The round still ends on time.
7. During a round, `home`, wait past the deadline, `resume`. "Time's Up!" is there at once.
8. During a round, leave with "Go Back To Categories". No alert appears later on the home screen.

## Gotchas

- For steps 6 to 8 use `launch -timerDuration 15`. To see when a round ended, note `date +%s` at Start and poll `ui` for "Time's Up!".
- The first word after a list runs out is logged as "Reset used words and selected", not "Selected word".
- Stop shows the same "Time's Up!" alert as the clock. That is how the app works today.
- The buzzer can't be heard from here. Report it as UNTESTED.
- The simulator never auto-locks, so staying awake during a round is UNTESTED too.
