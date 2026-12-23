# Categories and Kids Mode words

Each category has its own word list. Kids Mode swaps in word lists for children, with three difficulties.

## Sub-features

- A scrolling list of 11 categories, including Random. Kids Mode has its own six: Animals, Food, Toys & Games, Home, Nature and Random
- Kids Mode, with Easy, Medium and Hard
- No word repeats within a round until the list runs out
- No alcohol words in Kids Mode

## How to get to it (user POV)

- Categories are the home screen.
- Kids Mode is a switch in settings. The difficulty picker appears under it when it is on.

## Driving it with qa.sh

Preconditions: `reset` then `launch`.

1. Scroll the home screen to the end. Every category opens a game and Start shows a word.
2. `tapid settingsButton`, `tapid kidsModeToggle`. The difficulty picker appears, with Medium selected.
3. For Easy, Medium and Hard: choose it, `tap Done`, play one category and Random, and tap Pass about 20 times. Read the words with `grep -i "selected" "$($qa RUN log)"`, which also catches the first word after a list runs out.
4. Easy words are short and simple. For the alcohol check, play Food on Hard to the end of its list with `launch -timerDuration 900`: 20 words prove little. Beer, wine, rum and whiskey must not appear.
5. No word appears twice in one round.
6. Turn Kids Mode off. The picker goes away and the adult lists are back.

## Gotchas

- The log keeps growing over the whole run. Note its line count before a round and read from there.
- The lists are in `WhatThePhrase/Assets/WordLists/`. Read them for candidates to look for, not as proof.
