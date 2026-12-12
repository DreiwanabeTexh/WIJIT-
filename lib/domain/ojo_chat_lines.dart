/// OJO's chats (spec 014): little moments between reminders. They are not
/// reminders: nothing is stored, held, snoozed or retried. Pure Dart.
///
/// Lines are drafted by Dev 3 for the experimental build; Dev 2 to review
/// (`docs/roles/dev2-notes.md`, D38). Every line and punchline is at most
/// 40 characters (the bubble's two lines, as D36), checked by a test.
library;

/// What kind of chat it is. It picks OJO's pose, emote and button.
enum ChatKind {
  wellbeing,
  motivation,
  joke,
  oneLiner,
  movie,
  screenStat,
  season,

  /// A heads-up before an event, dose or alarm (D48); never picked at random.
  headsUp,
}

/// One chat line. A [punchline] makes it a two-beat joke: the bubble asks,
/// the button says "Why?", and a tap shows the punchline.
class ChatLine {
  const ChatLine(this.text, {this.punchline});

  final String text;
  final String? punchline;

  @override
  String toString() => punchline == null ? text : '$text / $punchline';
}

/// Check-ins: kind, never pushy (WIJIT never guilt-trips).
const wellbeingLines = [
  ChatLine('How are you, really? 💛'),
  ChatLine('Proud of you today. 💛'),
  ChatLine('Breathe in... and out. 🌬️'),
  ChatLine('Kumain ka na ba? Kain muna! 🍚'),
  ChatLine('Rest is productive too. 💛'),
  ChatLine("Rough day? I'm right here. 🫶"),
  ChatLine('Unclench your jaw. Better? 😌'),
  ChatLine('Drop your shoulders. Ahh. 😌'),
  ChatLine("You're doing better than you think."),
  ChatLine('Text someone you love today? 💌'),
  ChatLine('Be kind to yourself today. 💛'),
  ChatLine('Ingat ka palagi, ha? 💛'),
];

/// Pep talk, plus short well-known quotes (public domain or folk sayings).
const motivationLines = [
  ChatLine('Small steps still count! ✨'),
  ChatLine('Progress, not perfection. ✨'),
  ChatLine('One thing at a time. Kaya mo! 💪'),
  ChatLine("Laban lang! Kaya mo 'yan! 💪"),
  ChatLine('Future you says thank you! ✨'),
  ChatLine('Done is better than perfect. ✅'),
  ChatLine("You've survived 100% of bad days. 💪"),
  ChatLine('Well begun is half done. —Aristotle'),
  ChatLine('Slow progress is still progress. 🐢'),
  ChatLine('This too shall pass. 🌈'),
  ChatLine('Dream big, start small. ✨'),
  ChatLine('Rome was not built in a day. 🏛️'),
];

/// Two-beat jokes: the setup, then the punchline after a tap.
const jokeLines = [
  ChatLine(
    'Why did the phone wear glasses?',
    punchline: 'It lost its contacts! 😂',
  ),
  ChatLine(
    "Why don't eggs tell jokes?",
    punchline: "They'd crack each other up! 🥚",
  ),
  ChatLine('What do you call a sleeping bull?', punchline: 'A bulldozer! 😴'),
  ChatLine('Why was the math book sad?', punchline: 'Too many problems. 📚'),
  ChatLine('What do you call fake spaghetti?', punchline: 'An impasta! 🍝'),
  ChatLine(
    "Why can't a bike stand on its own?",
    punchline: "It's two tired! 🚲",
  ),
  ChatLine(
    'What did the ocean say to the shore?',
    punchline: 'Nothing. It just waved! 👋',
  ),
  ChatLine(
    'Why did the scarecrow get an award?',
    punchline: 'Outstanding in his field! 🌾',
  ),
  ChatLine('What do you call a bear, no teeth?', punchline: 'A gummy bear! 🧸'),
  ChatLine(
    'Why do bees have sticky hair?',
    punchline: 'They use honeycombs! 🐝',
  ),
  ChatLine(
    'Bakit malungkot ang kalendaryo?',
    punchline: 'Bilang na ang araw niya! 📅',
  ),
  ChatLine(
    'Anong sabi ng kape sa asukal?',
    punchline: 'Ikaw ang tamis ng buhay ko. ☕',
  ),
  ChatLine('Anong tanong kapag nauuhaw?', punchline: 'Edi what-er! 💦'),
  ChatLine('Why did the banana stretch?', punchline: 'To split! 🍌'),
  ChatLine('Anong hayop laging inaantok?', punchline: 'Edi ant-ok! 🐜'),
  ChatLine('Anong number ang hobby matulog?', punchline: 'Edi an-2-k! 😴'),
  ChatLine('Paano ka pinapainom ng ocean?', punchline: 'Edi nag-wave! 🌊'),
];

/// Witty one-liners: no tap needed.
const oneLinerLines = [
  ChatLine("I'm not lazy. I'm energy-saving. 🔋"),
  ChatLine('I put the "pro" in procrastinate. 😅'),
  ChatLine("I'm on a seafood diet. I see food! 🍤"),
  ChatLine('My bed and I? Perfect match. 😴'),
  ChatLine('Adulting is hard. Snack break? 🍪'),
  ChatLine('Running late is my cardio. 🏃'),
  ChatLine('Plot twist: you drink water. 💦'),
  ChatLine("Brain.exe stopped. Reboot? 🔄"),
  ChatLine('Me: one more scroll. Also me: 3 AM.'),
  ChatLine('Sana all may tulog na 8 hours. 😴'),
];

/// Movie-night lines: short nods to famous lines everyone knows, in OJO's
/// own words, plus a few classic catchphrases.
const movieLines = [
  ChatLine('May the focus be with you. ✨'),
  ChatLine('To infinity and... a water break! 🚀'),
  ChatLine('Just keep stretching, stretching! 🐠'),
  ChatLine('Hakuna matata! No worries today. 🦁'),
  ChatLine('Let it go... the stress, I mean. ❄️'),
  ChatLine("I'll be back. With snacks. 🤖"),
  ChatLine("You're a wizard at this! 🪄"),
  ChatLine("There's no place like home. 🏠"),
  ChatLine('Houston, we have a snack break. 🚀'),
  ChatLine('Ka-chow! Speedy break! ⚡'),
  ChatLine("You've got a friend in me. 🤠"),
  ChatLine('Why so serious? Smile ka naman! 😄'),
  ChatLine('Great power, great eye breaks. 🕷️'),
  ChatLine('Ohana means you never walk alone. 🌺'),
];

/// Screen-time facts. `{t}` becomes a duration such as "1h 20m". The first
/// pool is for unbroken use, the second for today's total.
const screenStreakLines = [
  '{t} straight on screen! Eyes ok? 👀',
  '{t} nonstop! Look far for 20s? 👀',
  "{t} of scrolling. I'm impressed! 😅",
];
const screenTodayLines = [
  '{t} on screen today. Stretch? 📱',
  'Screen today: {t}. Quick rest? 👀',
  "Today's screen time: {t}. Break? 🌿",
];

/// The longest duration text the templates must fit ("12h 59m").
const longestDuration = '12h 59m';

/// Christmas chats, Dec 16 to 25 (D46). Pinoy Christmas: Simbang Gabi,
/// Noche Buena, monito monita. AI draft, Dev 2 to review.
const christmasLines = [
  ChatLine('Merry almost-Christmas! Proud of you 🎄'),
  ChatLine('Simbang Gabi? Tulog nang maaga ha! ⛪'),
  ChatLine('Puto bumbong break? Tubig din! 💦'),
  ChatLine('Monito monita ready ka na? 🎁'),
  ChatLine('Noche Buena soon! Pace yourself 🍖'),
  ChatLine('Ber months finale na! You made it ✨'),
  ChatLine('Jose Mari Chan would be proud. 🎶'),
  ChatLine('Christmas rush? Breathe muna. 🎄'),
];

/// Check-ins with the user's first name in place of `{name}` (D46). The name
/// stays on the phone. A name over 12 letters is not used.
const namedLines = [
  'Hi {name}! Proud of you today. 💛',
  '{name}, kumain ka na ba? 🍚',
  'Ingat lagi, {name}! 💛',
  '{name}, you are doing great! ✨',
  'Kumusta ka, {name}? 💛',
];
