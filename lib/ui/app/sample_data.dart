import 'app_controller.dart';

/// Fills the app with believable everyday items for a demo or the video:
/// medications, alarms, events, notes and timers (experimental build). Goes
/// through Dev 3's view-models, so meds and alarms are armed natively like
/// ones the user typed. Skips anything whose title is already there, so
/// running it twice adds nothing. Returns how many items it added.
Future<int> fillSampleData(AppController app, DateTime now) async {
  final m = app.models;
  if (m == null) return 0;
  var added = 0;
  const everyDay = {1, 2, 3, 4, 5, 6, 7};
  DateTime day(int inDays, int hour, [int minute = 0]) =>
      DateTime(now.year, now.month, now.day + inDays, hour, minute);

  final meds = {for (final x in m.meds.medications) x.name};
  for (final (name, dose, minutes, notes) in const [
    ('Vitamin C', '500 mg', 8 * 60, 'After breakfast.'),
    ('Losartan', '50 mg', 20 * 60, 'Maintenance. Never skip, with water.'),
    ('Cetirizine', '10 mg', 21 * 60 + 30, 'For allergies, before bed.'),
  ]) {
    if (meds.contains(name)) continue;
    await m.meds.addMedication(
      name: name,
      dosage: dose,
      scheduleMinutesOfDay: [minutes],
      repeatDays: everyDay,
      notes: notes,
    );
    added++;
  }

  final alarms = {for (final x in m.alarms.alarms) x.title};
  for (final (title, minutes, days, message) in const [
    ('Morning class', 6 * 60 + 30, {1, 2, 3, 4, 5}, 'IT 311 at 8! Bangon na.'),
    ('Weekend jog', 6 * 60, {6}, 'Sapatos on, tara na!'),
  ]) {
    if (alarms.contains(title)) continue;
    await m.alarms.addAlarm(
      title: title,
      timeOfDayMinutes: minutes,
      repeatDays: days,
      message: message,
    );
    added++;
  }

  final events = {for (final x in m.events.events) x.title};
  for (final (title, date, birthday) in [
    ('Group call: video edit', day(1, 19), false),
    ('Org Christmas party', day(4, 18), false),
    ("Lola's birthday", day(20, 9), true),
  ]) {
    if (events.contains(title)) continue;
    await m.events.addEvent(
      title: title,
      eventDate: date,
      isBirthday: birthday,
      recurYearly: birthday ? true : null,
    );
    added++;
  }

  final notes = {for (final x in m.notes.notes) x.title};
  for (final (title, content, pinned) in const [
    (
      'Final video checklist',
      '• Sanctuary walkthrough\n• OJO peeking over TikTok\n'
          '• Gaming Gate: play a match, then Victory\n'
          '• Keyboard stays open while OJO peeks\n• Export 1080p and upload',
      true,
    ),
    ('Grocery', 'Tubig 6L, bananas, oats, eggs, Milo', false),
    ('Monito monita', 'Wishlist: tumbler, socks, notebook. Budget ₱300', false),
    (
      'Study plan',
      'Mon: IT 311 widget trees\nTue: drift + SQLite\n'
          'Wed: rehearse the script (8:47)',
      false,
    ),
  ]) {
    if (notes.contains(title)) continue;
    await m.notes.addNote(title: title, content: content, isPinned: pinned);
    added++;
  }

  final timers = {for (final x in m.timers.timers) x.label};
  for (final (label, seconds) in const [
    ('Pomodoro', 25 * 60),
    ('Pancit canton', 3 * 60),
    ('Power nap', 20 * 60),
  ]) {
    if (timers.contains(label)) continue;
    await m.timers.addTimer(label: label, durationSeconds: seconds);
    added++;
  }
  return added;
}
