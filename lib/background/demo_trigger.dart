import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/models/reminder.dart';
import '../domain/heads_up.dart';
import '../domain/ojo_chat.dart';
import '../domain/ojo_dialogue.dart';
import '../domain/ojo_state_machine.dart';
import '../platform/context_gate.dart';
import '../platform/context_snapshot.dart';
import '../platform/nudge_settings.dart';
import '../platform/overlay_request.dart';

/// Video demos, experimental build only: shows a real OJO bubble on cue, fired
/// from a PC over adb, so a take does not wait an hour for the real timing.
/// The bubbles come from the same code as the genuine ones (OjoDialogue,
/// chatBubble, headsUpChat), so they look and move the same. It decides
/// nothing for the user and stores nothing.
///
/// ```
/// adb shell am broadcast -n com.wijit.wijit.exp/com.wijit.wijit.background.DemoTriggerReceiver \
///   --es what water [--es stage mix] [--es text "..."]
/// ```
/// `what`: water, stretch, screen, bedtime, chat, headsup, say.
/// Optional: `text` (the line), `stage` (corner, edge, top, bottom, sneak,
/// walk, run, trip, or mix for a random one), `corner` (bottomLeft,
/// bottomRight), `pose`, `welcome=true` (back from a game), `retry=true`,
/// `tone` (cheerful, chill, minimal). Heads-up: `title`, `in` (minutes),
/// `type` (event, med, alarm, birthday), `allday=true`. Say: `text`, `button`.
class DemoTrigger {
  DemoTrigger(Random random)
    : _dialogue = OjoDialogue(random),
      _chats = ChatPicker(random);

  final OjoDialogue _dialogue;
  final ChatPicker _chats;

  static const _kinds = {
    'water': ReminderKind.water,
    'stretch': ReminderKind.stretch,
    'screen': ReminderKind.screenTime,
    'bedtime': ReminderKind.bedtime,
  };

  /// Shows the bubble [args] describe. Returns what happened, for the log.
  Future<String> fire(
    ContextGate gate,
    Map<String, String> args,
    DateTime now,
  ) async {
    ContextSnapshot? facts;
    if (args['what'] == 'chat') {
      try {
        facts = await gate.snapshot(); // screen-time facts, like Try a chat
      } catch (_) {
        facts = null;
      }
    }
    final request = requestFor(args, now, facts: facts);
    if (request == null) return 'DEMO_SKIPPED ${args['what']}';
    try {
      await gate.showOverlay(request);
      return 'DEMO_SHOWN ${args['what']}';
    } on PlatformException catch (e) {
      return 'DEMO_REFUSED ${e.code}';
    }
  }

  /// The bubble for [args], or null when [args] asks for nothing it knows.
  @visibleForTesting
  OverlayRequest? requestFor(
    Map<String, String> args,
    DateTime now, {
    ContextSnapshot? facts,
  }) {
    final corner = OverlayCorner.values.firstWhere(
      (c) => c.name == args['corner'],
      orElse: () => OverlayCorner.bottomRight,
    );
    final stage = args['stage'];
    final mix = stage == 'mix';
    final text = args['text']?.trim();
    final what = args['what'];

    OverlayRequest? request;
    final kind = _kinds[what];
    if (kind != null) {
      request = _dialogue.bubbleFor(
        OjoNudge(
          reminderId: 0,
          kind: kind,
          title: kind.name,
          welcomeBack: args['welcome'] == 'true',
        ),
        now,
        corner,
        tone: NudgeTone.values.firstWhere(
          (t) => t.name == args['tone'],
          orElse: () => NudgeTone.cheerful,
        ),
        pose: args['pose'],
        retry: args['retry'] == 'true',
        spots: mix ? SpotsMode.mix : SpotsMode.corner,
      );
      if (text != null && text.isNotEmpty) {
        request = OverlayRequest(
          pose: request.pose,
          text: text,
          actionLabel: request.actionLabel,
          corner: corner,
          prop: request.prop,
          stage: request.stage,
        );
      }
    } else {
      final chat = switch (what) {
        'chat' => _chats.pick(
          now,
          anyTime: true,
          screenOnSince: facts?.screenOnSince,
          screenOnToday: facts?.screenOnToday,
        ),
        'headsup' => _headsUp(args, now),
        'say' when text != null && text.isNotEmpty => OjoChat(
          kind: ChatKind.wellbeing,
          text: text,
        ),
        _ => null,
      };
      if (chat == null) return null;
      request = _dialogue.bubbleFor(
        OjoNudge(
          reminderId: 0,
          kind: ReminderKind.custom,
          title: chat.text,
          chat: chat,
        ),
        now,
        corner,
        spots: mix ? SpotsMode.mix : SpotsMode.corner,
      );
      if (what == 'say') {
        // Any line, its own button and pose, no emote.
        request = OverlayRequest(
          pose: args['pose'] ?? 'talk',
          text: text!,
          actionLabel: args['button'] ?? 'Nice',
          corner: corner,
          stage: request.stage,
        );
      }
    }
    return stage == null || mix ? request : request.copyWith(stage: stage);
  }

  OjoChat? _headsUp(Map<String, String> args, DateTime now) {
    final title = args['title']?.trim();
    if (title == null || title.isEmpty) return null;
    final kind = HeadsUpKind.values.firstWhere(
      (k) => k.name == args['type'],
      orElse: () => HeadsUpKind.event,
    );
    final at = now.add(Duration(minutes: int.tryParse(args['in'] ?? '') ?? 30));
    return headsUpChat(
      HeadsUp(
        key: 'demo',
        kind: kind,
        title: title,
        at: at,
        from: now,
        until: at,
        allDay: args['allday'] == 'true',
      ),
      now,
    );
  }
}
