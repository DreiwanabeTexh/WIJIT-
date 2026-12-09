import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/reminder.dart';
import '../../domain/ojo_dialogue.dart';
import '../widgets/ojo.dart';
import '../widgets/ojo_puppet_parts.dart';

/// OJO's voice (Settings > OJO personality).
enum OjoTone { cheerful, chill, minimal }

/// The eight reminder types shown in the design. Soft = wellness nudge, hard = firm schedule.
enum WjType { water, stretch, screen, bedtime, meds, alarm, event, birthday }

/// Display metadata for one [WjType] (the design's `TYPES` catalog).
///
/// Types with a [dialogue] kind (the four wellness ones) show OJO's real lines
/// from `lib/domain/ojo_dialogue.dart`, Dev 2's own, so previews, quick picks
/// and "Test a peek" read the same as the real peeks. The other types keep the
/// short example lines given here.
class WjTypeInfo {
  const WjTypeInfo({
    required this.label,
    required this.long,
    required this.icon,
    required this.soft,
    required this.pose,
    required this.pill,
    required this.reply,
    required this.blurb,
    this.dialogue,
    Map<OjoTone, String> lines = const {},
    List<String> presets = const [],
    this.prominent = false,
  }) : // Private fields can't be named parameters; the getters below read them.
       // ignore: prefer_initializing_formals
       _lines = lines,
       // ignore: prefer_initializing_formals
       _presets = presets;

  final String label, long, pill, reply, blurb;
  final IconData icon;
  final bool soft, prominent;
  final OjoPose pose;

  /// The kind whose domain dialogue this type reads, or null to use its own.
  final ReminderKind? dialogue;
  final Map<OjoTone, String> _lines;
  final List<String> _presets;

  /// One line per tone. Cheerful is the daytime line, chill the calm one
  /// (D27) and minimal the short one (D26).
  Map<OjoTone, String> get lines {
    final kind = dialogue;
    if (kind == null) return _lines;
    return {
      OjoTone.cheerful: OjoDialogue.dayLines[kind]!.first,
      OjoTone.chill: OjoDialogue.nightLines[kind]!.first,
      OjoTone.minimal: OjoDialogue.minimalLines[kind]!.first,
    };
  }

  /// The "What OJO says" quick picks; the first is the default message.
  List<String> get presets {
    final kind = dialogue;
    return kind == null ? _presets : OjoDialogue.dayLines[kind]!;
  }
}

const wjTypes = <WjType, WjTypeInfo>{
  WjType.water: WjTypeInfo(
    label: 'Water',
    long: 'Water',
    icon: LucideIcons.glassWater,
    soft: true,
    dialogue: ReminderKind.water,
    pose: OjoPose.talk,
    pill: 'On it!',
    reply: 'Nice! Hydro buddy.',
    blurb: 'Little sips through the day',
  ),
  WjType.stretch: WjTypeInfo(
    label: 'Stretch',
    long: 'Stand up & stretch',
    icon: LucideIcons.personStanding,
    soft: true,
    dialogue: ReminderKind.stretch,
    pose: OjoPose.wave,
    pill: 'On it!',
    reply: 'Nice! Roll those shoulders.',
    blurb: 'When you sit too long',
  ),
  WjType.screen: WjTypeInfo(
    label: 'Screen time',
    long: 'Doomscroll check',
    icon: LucideIcons.smartphone,
    soft: true,
    dialogue: ReminderKind.screenTime,
    pose: OjoPose.talk,
    pill: 'In a bit',
    reply: "I'll remind you in a bit!",
    blurb: 'A check after long scrolls',
  ),
  WjType.bedtime: WjTypeInfo(
    label: 'Bedtime',
    long: 'Bedtime wind-down',
    icon: LucideIcons.moon,
    soft: true,
    dialogue: ReminderKind.bedtime,
    pose: OjoPose.sleep,
    pill: 'In a bit',
    reply: 'Okay! Sweet dreams soon.',
    blurb: 'A sleepy nudge before bed',
  ),
  WjType.meds: WjTypeInfo(
    label: 'Meds',
    long: 'Medication',
    icon: LucideIcons.pill,
    soft: false,
    pose: OjoPose.talk,
    pill: 'Taken',
    reply: 'Nice! Logged for today.',
    lines: {
      OjoTone.cheerful: 'Time for your meds.',
      OjoTone.chill: 'Meds, whenever you are ready.',
      OjoTone.minimal: 'Medication.',
    },
    presets: [
      'Time for your tablet.',
      'Meds o-clock! Got water?',
      'Medicine time, 1 tablet.',
    ],
    blurb: 'Never miss a dose',
    prominent: true,
  ),
  WjType.alarm: WjTypeInfo(
    label: 'Alarm',
    long: 'Alarm',
    icon: LucideIcons.alarmClock,
    soft: false,
    pose: OjoPose.wave,
    pill: 'I am up',
    reply: 'Good morning, sunshine!',
    lines: {
      OjoTone.cheerful: 'Rise and shine, sleepyhead!',
      OjoTone.chill: 'Morning. Take your time.',
      OjoTone.minimal: 'Alarm.',
    },
    presets: ['Rise and shine, sleepyhead!', 'New day, new sips!', 'Up we go!'],
    blurb: 'Wake-ups and time checks',
  ),
  WjType.event: WjTypeInfo(
    label: 'Events',
    long: 'Event',
    icon: LucideIcons.calendarHeart,
    soft: false,
    pose: OjoPose.curious,
    pill: 'Got it',
    reply: 'Have fun!',
    lines: {
      OjoTone.cheerful: 'Heads up, it starts soon!',
      OjoTone.chill: 'Something starts soon.',
      OjoTone.minimal: 'Event soon.',
    },
    presets: [
      'Heads up, it starts soon!',
      'Almost time! Ready?',
      'See you there!',
    ],
    blurb: 'Plans, classes and meetups',
  ),
  WjType.birthday: WjTypeInfo(
    label: 'Birthday',
    long: 'Birthday',
    icon: LucideIcons.cake,
    soft: false,
    pose: OjoPose.wave,
    pill: 'Sent love',
    reply: 'Aww, so sweet!',
    lines: {
      OjoTone.cheerful: 'Someone has a birthday today!',
      OjoTone.chill: 'A birthday today.',
      OjoTone.minimal: 'Birthday.',
    },
    presets: [
      'Cake day! Send a hug?',
      'Someone is a year older!',
      'Birthday today!',
    ],
    blurb: 'Never forget a cake day',
  ),
};

const softTypes = [WjType.water, WjType.stretch, WjType.screen, WjType.bedtime];
const hardTypes = [WjType.alarm, WjType.meds, WjType.event, WjType.birthday];

/// Interval chips for each soft type (the design's `INTERVALS`).
const intervalOptions = <WjType, (String, List<String>)>{
  WjType.water: ('Every', ['1h', '2h', '3h']),
  WjType.stretch: ('After sitting', ['45m', '1h', '2h']),
  WjType.screen: ('After scrolling', ['30m', '45m', '1h']),
  WjType.bedtime: ('Wind down', ['15m', '30m', '1h']),
};

extension WjTypeX on WjType {
  WjTypeInfo get info => wjTypes[this]!;

  /// What OJO holds up when he peeks for this type: a glass of water, the
  /// phone for screen time. Null for the rest. (Drawn once the props' art is
  /// bundled, see `OjoPuppet.prop`.)
  PuppetProp? get prop => switch (this) {
    WjType.water => PuppetProp.cup,
    WjType.screen => PuppetProp.phone,
    _ => null,
  };

  /// The data-layer kind a soft type is stored as.
  ReminderKind get kind => switch (this) {
    WjType.water => ReminderKind.water,
    WjType.stretch => ReminderKind.stretch,
    WjType.screen => ReminderKind.screenTime,
    WjType.bedtime => ReminderKind.bedtime,
    WjType.alarm => ReminderKind.alarm,
    WjType.meds => ReminderKind.med,
    WjType.event || WjType.birthday => ReminderKind.event,
  };
}

/// The design type for a stored reminder, or null for kinds the design doesn't show.
WjType? typeForKind(ReminderKind kind) => switch (kind) {
  ReminderKind.water => WjType.water,
  ReminderKind.stretch => WjType.stretch,
  ReminderKind.screenTime => WjType.screen,
  ReminderKind.bedtime => WjType.bedtime,
  ReminderKind.alarm => WjType.alarm,
  ReminderKind.med => WjType.meds,
  ReminderKind.event => WjType.event,
  _ => null,
};

/// Why a nudge waited (the design's `REASONS`), keyed by the data layer's reason names.
class GateReason {
  const GateReason(this.label, this.icon, this.rule);
  final String label, rule;
  final IconData icon;
}

const gateReasons = <String, GateReason>{
  'game': GateReason(
    'Mobile game',
    LucideIcons.gamepad2,
    'A game or quiet app is open',
  ),
  'video': GateReason(
    'Fullscreen video',
    LucideIcons.monitorPlay,
    'Video plays fullscreen in landscape',
  ),
  'call': GateReason(
    'Active call',
    LucideIcons.phone,
    'You are on a phone or voice call',
  ),
  'dnd': GateReason(
    'Do Not Disturb',
    LucideIcons.bellOff,
    'System Do Not Disturb is on',
  ),
};
