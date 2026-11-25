import 'package:drift/drift.dart';

import '../models/schedule_event.dart';
import '../repositories/event_repository.dart';
import 'db_codecs.dart';
import 'wijit_database.dart';

/// Drift/SQLite implementation of [EventRepository].
class DriftEventRepository implements EventRepository {
  DriftEventRepository(this._db);

  final WijitDatabase _db;

  ScheduleEvent _mapRow(EventRow row) => ScheduleEvent(
    id: row.id,
    title: row.title,
    description: row.description,
    eventDate: decodeDateTime(row.eventDateMicros),
    isBirthday: row.isBirthday,
    isAllDay: row.isAllDay,
    recurYearly: row.recurYearly,
    remindBeforeMinutes: row.remindBeforeMinutes,
    enabled: row.enabled,
    acknowledgedOccurrence: decodeNullableDateTime(
      row.acknowledgedOccurrenceMicros,
    ),
    createdAt: decodeDateTime(row.createdAtMicros),
    updatedAt: decodeDateTime(row.updatedAtMicros),
  );

  @override
  Future<List<ScheduleEvent>> getAll() async {
    final rows =
        await (_db.select(_db.events)..orderBy([
              (t) => OrderingTerm.asc(t.eventDateMicros),
              (t) => OrderingTerm.asc(t.id),
            ]))
            .get();
    return List.unmodifiable(rows.map(_mapRow));
  }

  @override
  Future<ScheduleEvent?> getById(int id) async {
    final row = await (_db.select(
      _db.events,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapRow(row);
  }

  @override
  Future<List<ScheduleEvent>> getUpcoming(DateTime from, DateTime to) async {
    final rows = await (_db.select(
      _db.events,
    )..where((t) => t.enabled.equals(true))).get();
    final matches = <(ScheduleEvent, DateTime)>[];
    for (final row in rows) {
      final event = _mapRow(row);
      final occ = event.nextOccurrenceOnOrAfter(from);
      if (occ != null && !occ.isAfter(to)) {
        matches.add((event, occ));
      }
    }
    matches.sort((a, b) {
      final cmp = a.$2.compareTo(b.$2);
      return cmp != 0 ? cmp : a.$1.id.compareTo(b.$1.id);
    });
    return List.unmodifiable(matches.map((pair) => pair.$1));
  }

  @override
  Future<List<ScheduleEvent>> getDue(DateTime now) async {
    final rows = await (_db.select(
      _db.events,
    )..where((t) => t.enabled.equals(true))).get();
    final matches = <(ScheduleEvent, DateTime)>[];
    for (final row in rows) {
      final event = _mapRow(row);
      if (!event.isDueAt(now)) continue;
      final occ = event.nextOccurrenceOnOrAfter(now)!;
      matches.add((event, occ));
    }
    matches.sort((a, b) {
      final cmp = a.$2.compareTo(b.$2);
      return cmp != 0 ? cmp : a.$1.id.compareTo(b.$1.id);
    });
    return List.unmodifiable(matches.map((pair) => pair.$1));
  }

  @override
  Future<ScheduleEvent> create(ScheduleEventDraft draft) async {
    final id = await _db
        .into(_db.events)
        .insert(
          EventsCompanion.insert(
            title: draft.title,
            description: Value(draft.description),
            eventDateMicros: encodeDateTime(draft.eventDate),
            isBirthday: Value(draft.isBirthday),
            isAllDay: Value(draft.isAllDay),
            recurYearly: Value(draft.recurYearly),
            remindBeforeMinutes: Value(draft.remindBeforeMinutes),
            enabled: Value(draft.enabled),
            acknowledgedOccurrenceMicros: Value(
              encodeNullableDateTime(draft.acknowledgedOccurrence),
            ),
            createdAtMicros: encodeDateTime(draft.createdAt),
            updatedAtMicros: encodeDateTime(draft.updatedAt),
          ),
        );
    return ScheduleEvent(
      id: id,
      title: draft.title,
      description: draft.description,
      eventDate: draft.eventDate,
      isBirthday: draft.isBirthday,
      isAllDay: draft.isAllDay,
      recurYearly: draft.recurYearly,
      remindBeforeMinutes: draft.remindBeforeMinutes,
      enabled: draft.enabled,
      acknowledgedOccurrence: draft.acknowledgedOccurrence,
      createdAt: draft.createdAt,
      updatedAt: draft.updatedAt,
    );
  }

  @override
  Future<void> update(ScheduleEvent event) async {
    final updated =
        await (_db.update(
          _db.events,
        )..where((t) => t.id.equals(event.id))).write(
          EventsCompanion(
            title: Value(event.title),
            description: Value(event.description),
            eventDateMicros: Value(encodeDateTime(event.eventDate)),
            isBirthday: Value(event.isBirthday),
            isAllDay: Value(event.isAllDay),
            recurYearly: Value(event.recurYearly),
            remindBeforeMinutes: Value(event.remindBeforeMinutes),
            enabled: Value(event.enabled),
            acknowledgedOccurrenceMicros: Value(
              encodeNullableDateTime(event.acknowledgedOccurrence),
            ),
            createdAtMicros: Value(encodeDateTime(event.createdAt)),
            updatedAtMicros: Value(encodeDateTime(event.updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('ScheduleEvent ${event.id} does not exist');
    }
  }

  @override
  Future<void> acknowledgeOccurrence(
    int id,
    DateTime occurrence, {
    required DateTime updatedAt,
  }) async {
    final updated =
        await (_db.update(_db.events)..where((t) => t.id.equals(id))).write(
          EventsCompanion(
            acknowledgedOccurrenceMicros: Value(encodeDateTime(occurrence)),
            updatedAtMicros: Value(encodeDateTime(updatedAt)),
          ),
        );
    if (updated == 0) {
      throw StateError('ScheduleEvent $id does not exist');
    }
  }

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_db.events)..where((t) => t.id.equals(id))).go();
  }
}
