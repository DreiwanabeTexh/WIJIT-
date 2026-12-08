# OJO's lines (draft for Dev 2 to edit)

**Status: confirmed by Dev 2 on 2026-12-08** (AI draft, edited by Dev 2). The code
(`lib/domain/ojo_dialogue.dart`) uses exactly these lines; change them here and in the code together.

How to edit: change any line, delete any line, or add one. Keep **2–3 lines per box**, and keep each
line **short (about 7 words or fewer)**, because the bubble is small. Emoji are fine if you want them;
the draft has none.

## Rules the lines follow (from your decisions)
- **Day** (06:00–20:59): cheerful buddy voice (D1), `peek` pose.
- **Night** (21:00–05:59): calmer words, `sleepy` pose (D5, D15, D18).
- **Bedtime** always uses the calm voice and `sleepy` pose, at any hour (D5).
- **Welcome back**: shown once after the user was busy (game, call…), `happy` pose (D8).
- **Custom reminders**: OJO says the user's "What OJO says" line, or the title when that is blank, so
  no lines are needed here.
- **The user's line** ("What OJO says" in the reminder editor) joins the pools below for cheerful and
  chill by day. Night, welcome back and minimal use only these pools (D32).
- OJO never shows the same line twice in a row for one type (D2).

## Water 💧 · button: **On it!**
| Day | Night | Welcome back |
|---|---|---|
| Water time! You got this! 💦 | A little sip before bed? | Welcome back! Water break? |
| Sip sip, hooray! Drink up? 🌊 | 0big, 1big, 2big you drink! 😆 | Good game! Now, some water? |
| Your body says: water, please! 💦 | Sabi ni Haymitch: Drink up! 😏 | You're back! Grab a drink? |

## Stretch & screen break 🧘 · button: **On it!**
| Day | Night | Welcome back |
|---|---|---|
| Stretch break! Up up up! | Gentle stretch, then rest? | Welcome back! Stretch it out? |
| Shake it out, gerl 💃 | Gonna be gonna be golden, gonna be stretchen! 😻 | Nice one! Time to stretch? |
| Wiggle time! Quick stretch? | Hey, we do not want a CS neck! 🥺 | You're back! Stand up a bit? |

## Bedtime wind-down 🌙 · button: **In a bit** (always calm, `sleepy` pose)
| Any time | Welcome back |
|---|---|
| Sleepy yet? Tulog na tayo bes. 😴 | Welcome back. Pikit na please! 🥺 |
| Good job today, rest ka na baby ❤️ | All done? Let's get cozy. |
| Screens off soon? Sweet dreams. 🌝 | |

## Screen time 📱 · button: **In a bit**
(Not held during games, so it has no welcome-back lines; D7.)
| Day | Night |
|---|---|
| Phone break! Look far away! 👀 | Long scroll. Quick break for your eyes? |
| Eyes up! Phone down! 👁️👁️ | Sabi ng lolo ko, tumingin ka muna sa malayo. |
| You've been scrolling a while! | Eyes can't lie baby, rest mo muna 'yan. |

## Tones (D26, D27)
- **Cheerful:** all the lines above, as they are.
- **Chill:** the same lines, but always the **night** column (and bedtime's calm lines), by day too.
  Welcome-back lines are the same as cheerful.
- **Minimal:** the short lines below, for day, night and welcome back. **AI draft, Dev 2 to edit.**

| Type | Minimal lines |
|---|---|
| Water | Water time. · Drink some water. |
| Stretch | Stand and stretch. · Stretch break. |
| Bedtime | Bedtime soon. · Time to wind down. |
| Screen time | Long scroll. Take a break. · Eyes off the screen. |

## Button labels
| Type | Button | What a tap means |
|---|---|---|
| Water, stretch, custom | **On it!** | done (acted) |
| Bedtime, screen time | **In a bit** | snooze 15 min |