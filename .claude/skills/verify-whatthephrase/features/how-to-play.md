# How To Play

A sheet that explains the rules, scoring, game modes and timer.

## Sub-features

- Steps, scoring, game modes and the timer, on one scrolling page

## How to get to it (user POV)

- Tap the info button at the top left of the home screen. Leave with Done, or by swiping the sheet down.

## Driving it with qa.sh

Preconditions: `launch`, on the home screen.

1. `tapid infoButton`, then `shot info`. The page starts with "How To Play".
2. Scroll to the end and take a second screenshot. Nothing is cut off.
3. Compare each claim with the app: a correct guess earns 1 point, the default is 60 seconds, and settings change the duration.
4. `tap Done`. The home screen is back.

## Gotchas

- It is plain text, so a wrong claim here is a real problem. Check it against the app, not the source.
