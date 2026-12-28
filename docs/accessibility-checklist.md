# Accessibility checklist: VoiceOver and larger text

A hand check on a real iPhone, about 10 minutes. Run it before each release
and after big screen changes. The automatic tests (`test/accessibility_test.dart`)
already check button labels, touch target sizes, contrast and 200% text; this
checks what only a person can judge: reading order, wording, and when things
are announced.

Tick each line as it passes. If one doesn't match, note the step number and
what you heard.

## Before you start

- [ ] Settings > Accessibility > Accessibility Shortcut > tick **VoiceOver**
      (triple-click the side button turns it on and off)
- [ ] Open MyDay and turn VoiceOver on

| Do this | To |
|---|---|
| Swipe right / left with one finger | Move to the next / previous item |
| Double-tap anywhere | Tap the item VoiceOver is on |
| Swipe up or down with three fingers | Scroll |
| Draw a "Z" with two fingers | Go back or close a sheet |
| Swipe down with two fingers | Read everything from here |

If you get stuck, triple-click to turn VoiceOver off.

## 1. Home

Touch the top of the screen, then swipe right slowly through everything.

- [ ] 1.1 The date is read in full, like "Monday, December 28, Day 362" (not "Mon, Dec 28")
- [ ] 1.2 Then "Profile, button", then the greeting
- [ ] 1.3 The week card says how many days you've written this week; the sun drawing isn't read on its own
- [ ] 1.4 Each recent page card is one item, with its title and date; the tape and "p. 1" scribble aren't read separately
- [ ] 1.5 Morning pages, Gratitude and Evening reflection each say whether they're done
- [ ] 1.6 The bottom bar reads Home, Journal, Templates, Profile (Home selected), then "New page, button"
- [ ] 1.7 Nothing is read twice, and no button is read without a name

## 2. Journal

Double-tap **Journal** in the bar, then swipe right from the top.

- [ ] 2.1 "Journal", "Search, button", "Open month calendar, button", then "N pages this year"
- [ ] 2.2 Each day in the week strip is read with its date; today and the selected day are marked
- [ ] 2.3 Days you wrote on say so (not only shown by the dot)
- [ ] 2.4 Choosing a day you wrote on, its page on the timeline is read with the time and title
- [ ] 2.5 The month calendar opens, its days are read, and the two-finger "Z" closes it and returns to Journal

## 3. Writing a page

Double-tap **New page**, then **Blank page**.

- [ ] 3.1 Focus lands on the title field and the keyboard opens
- [ ] 3.2 Type "Test". The top bar reads "Back", then the date with a hint that it changes the date, then "Saved"
- [ ] 3.3 "Saved" is announced on its own after you stop typing, without moving to it
- [ ] 3.4 Every toolbar button has a name: font, background, cover, photos, mood, add block
- [ ] 3.5 Add a **Checklist**: the tick box, the item's text and a remove button are each read; ticking says checked
- [ ] 3.6 Add a **Rating**: each star is read like "Set rating to 3"
- [ ] 3.7 The ⋮ next to a block is read as "Block options"
- [ ] 3.8 The two-finger "Z" goes back, and the new page is on Home

## 4. Templates and Profile

- [ ] 4.1 Templates: each group chip is read with its name and whether it's selected
- [ ] 4.2 Template tiles are read by name; the preview pictures aren't read word by word
- [ ] 4.3 Profile: the name field, then the theme choices with the selected one marked
- [ ] 4.4 "App lock, switch, off" and "Send crash reports, switch, on", each with its explanation
- [ ] 4.5 The account and backup buttons, then Replay welcome tour and About, are all named

## 5. Larger text

Turn VoiceOver off. Settings > Accessibility > Display & Text Size > Larger Text:
turn on **Larger Accessibility Sizes** and drag the slider all the way right.

- [ ] 5.1 Home: nothing cut off, overlapping, or ending in "…" where it shouldn't
- [ ] 5.2 Journal
- [ ] 5.3 A page in the Editor, including its toolbar
- [ ] 5.4 Templates
- [ ] 5.5 Profile
- [ ] 5.6 Put the text size back afterwards

## 6. App lock (optional)

With app lock on and VoiceOver on, close MyDay for more than a minute, then open it.

- [ ] 6.1 "MyDay is locked" is read, with an unlock button

## Android (TalkBack)

The same steps work with TalkBack (Settings > Accessibility > TalkBack). Its
gestures: swipe right / left to move, double-tap to activate, two fingers to
scroll, swipe down then left to go back.
