# OJO's lines (draft for Dev 2 to edit)

**Status: confirmed by Dev 2 on 2026-12-08** (AI draft, edited by Dev 2). The code
(`lib/domain/ojo_dialogue.dart`) uses exactly these lines; change them here and in the code together.

How to edit: change any line, delete any line, or add one. Keep **2–4 lines per box** (D36), and keep
each line **40 characters or fewer** (a test checks it), because the bubble fits about 2 short lines. Emoji are fine if you want them;
the draft has none.

## Rules the lines follow (from your decisions)
- **Day** (06:00–20:59): cheerful buddy voice (D1). Pose by type (D35): water and screen time `talk`,
  stretch `happy` (the wave), custom `peek`. Water holds the **cup** and screen time the **phone**, at
  any hour.
- **Night** (21:00–05:59): calmer words, `sleepy` pose (D5, D15, D18).
- **Bedtime** always uses the calm voice and `sleepy` pose, at any hour (D5).
- **Welcome back**: shown once after the user was busy (game, call…), `happy` pose (D8).
- **Custom reminders**: OJO says the user's "What OJO says" line, or the title when that is blank, so
  no lines are needed here.
- **The user's line** ("What OJO says" in the reminder editor) joins the pools below for cheerful and
  chill by day. Night, welcome back and minimal use only these pools (D32).
- OJO never shows the same line twice in a row for one type (D2).
- **Retry** (the one peek after an ignored bubble, D14): the "no rush" lines below, same pose (D34).

## Water 💧 · button: **On it!**
| Day | Night | Welcome back |
|---|---|---|
| Water time! You got this! 💦 | A little sip before bed? | Welcome back! Water break? |
| Sip sip, hooray! Drink up? 🌊 | 0big, 1big, 2big you drink! 😆 | Good game! Now, some water? |
| Your body says: water, please! 💦 | Sabi ni Haymitch: Drink up! 😏 | You're back! Grab a drink? |
| Cup's ready! Sip with me? 🥤 | Little sip from my cup, then sleep. 🌙 | GG! Here's your cup. 🥤 |

## Stretch & screen break 🧘 · button: **On it!**
| Day | Night | Welcome back |
|---|---|---|
| Stretch break! Up up up! | Gentle stretch, then rest? | Welcome back! Stretch it out? |
| Shake it out, gerl 💃 | Gonna be golden, gonna be stretchen! 😻 | Nice one! Time to stretch? |
| Wiggle time! Quick stretch? | Hey, we do not want a CS neck! 🥺 | You're back! Stand up a bit? |
| Hi hi! Wave those arms up! 👋 | | |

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
| Eyes up! Phone down! 👁️👁️ | Doon ang tingin, doon doon ang tingin. |
| You've been scrolling a while! | Eyes can't lie baby, rest mo muna 'yan. |
| I'll hold the phone. Break ka muna! | I'll hold the phone. Sleep na? 📱 |

## Retry: "no rush" (D34)
Shown once, after a bubble was ignored. Every tone but minimal, by day and at night.
| Type | Lines |
|---|---|
| Water | Still here! No rush 💧 · Psst, your cup is waiting. 🥤 |
| Stretch | Still here! Stretch when ready. · No rush. Quick wiggle later? 👋 |
| Bedtime | No rush. Rest when you can. 🌙 · Still here, whenever ready. 😴 |
| Screen time | Still here. Break when ready. 📱 · No rush. Eyes up in a bit? 👀 |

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
| Bedtime, screen time | **In a bit** | snooze (the user's snooze setting, 10 min by default) |

## Home tap lines (D37): hand-off to Dev 3
For `lib/ui/screens/sanctuary_screen.dart`. Each line is 40 characters or fewer.

**Tap reactions** (`_reactions`, one per tap, in this order):
| Pose | Line |
|---|---|
| wave | Hi hi! Boop received! 👋 |
| curious | Ooh, ano gagawin natin? 👀 |
| talk | Psst! Sip ka muna ng tubig? 💦 |
| shh | Shh... I peek lang pag tahimik. |
| neutral | Andito lang ako, bes. 💛 |
| sleep | Zzz... huh? Gising na ako! 😴 |

**Grumpy, after 5 quick pokes** (`_pokedLines`, playful, never blaming):
- Hoy! Ticklish ako! 😤
- Hmph. Gentle pokes lang po.
- Okay okay, gising na ako! 😾
## Batch 2 (D40, 2026-12-09): Dev 2's new lines, cleaned up by Dev 3
Added after the existing lines in each pool (the first line of each pool is unchanged). Only
spelling, punctuation and the 40-character cap were touched.

| Pool | New lines |
|---|---|
| Water, day | Even Thanos needs a water break. 💜 · Snow lands on top. Drink water. ❄️ · Tubig muna, hindi puro iced coffee! ☕ · Tubig check! Stay fresh, bes! 💦 · Sabi ng baso mo, inom ka na raw, bes. 🥛 · Pantropiko oh, drink a bit naman oh ☀️ · Tubig muna bago mag-relapse, hey! 💧 |
| Water, welcome back | Welcome back! Isang shot ng tubig! 🥤 |
| Stretch, day | I volunteer as stretch tribute! ✌️ · Hulk stretch! Unfold that spine! 💚 · Stand up, 'wag puro shrimp posture! 🦐 · Posture check! Hindi ka letter C. 🧍 · Tala, tala, tala! Stretch arms up! ⭐ · Gento, gento, mag-stretch! 💪 · Stretch ka muna like Dingdong Dantes 🕺 |
| Stretch, welcome back | Nice game! Un-shrimp your back! 🦐 · Victory! Now stand and stretch! 🏆 |
| Bedtime | Go to sleep, little mockingjay. 🐦 · Puyat is not the way, bes. 😴 · Kahit si Spider-Man natutulog, teh. 🕷️ · Matulog ka na, hindi ka si Batman. 🦇 · Hi gerl. Pikit na, seryoso pls. 🥺 · Sleep or ma-evict ka sa bahay ni Kuya! 🏠 |
| Screen time, day | I can do this all day... ikaw, hindi! 📱 · Your eyes are begging for mercy na. 👁️ · Tama na scroll, 'di siya magcha-chat. 📵 · Time to recharge your batteries! 🔋 · Eyes up! Look at something green! 🌿 |
| Screen time, night | Doomscrolling at this hour? Jail. 🚔 · Rest those pretty eyes muna! 👀 |
| Chat jokes (spec 014) | Anong tanong kapag nauuhaw? → Edi what-er! 💦 · Why did the banana stretch? → To split! 🍌 · Anong hayop laging inaantok? → Edi ant-ok! 🐜 · Anong number ang hobby matulog? → Edi an-2-k! 😴 · Paano ka pinapainom ng ocean? → Edi nag-wave! 🌊 |
| Home taps | Boop! Hello, gerl! 👋 · Ooh, may chika ka ba? 👀 · Psst! Kape na naman? Tubig! 💦 · Shh... nagtatago tayo sa bashers. 🥷 · Always here for you, bes. 💛 · Zzz... five more minutes, please. 😴 |
| Home, 5 quick pokes | Hoy! Hindi ako stress ball! 😤 · Hmph! Gentle taps lang po, baby. · Sige, poke pa. Gising na ako! 😾 · Hala, personal space please! 🙈 · Stawp poking! Nakikiliti ako, hihi 🤭 |

Left out, for Dev 2 to decide: "Pax Silica ayaw, tubig din ayaw?" (a news/politics reference that
may not age well or read clearly to everyone).
