import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_hub/core/database/app_database.dart';
import 'package:life_hub/core/domain/planner_category.dart';
import 'package:life_hub/features/calendar/domain/occurrence_service.dart';
import 'package:life_hub/features/calendar/monthly/calendar_view_state.dart';

/// The Family Calendar's type chips.
enum FamilyEventKind {
  school('School'),
  practicesAndGames('Practices & games'),
  performances('Performances & competitions'),
  appointments('Appointments'),
  birthdays('Birthdays'),
  trips('Trips');

  const FamilyEventKind(this.label);

  final String label;

  /// What kind of family event [o] is, from its event type, or failing
  /// that its [category] (School, Sports, Appointments, Health); null when
  /// it is none of them.
  static FamilyEventKind? of(Occurrence o, PlannerCategory? category) {
    if (o.kind == OccurrenceKind.birthday) return birthdays;
    final type = o.event?.eventType;
    if (type != null) {
      return switch (type) {
        EventType.school => school,
        EventType.practice || EventType.game => practicesAndGames,
        EventType.performance || EventType.competition => performances,
        EventType.appointment => appointments,
        EventType.trip => trips,
      };
    }
    return switch (category) {
      PlannerCategory.school => school,
      PlannerCategory.sports => practicesAndGames,
      PlannerCategory.appointments || PlannerCategory.health => appointments,
      _ => null,
    };
  }
}

/// Who an occurrence is for: the event's or task's person, or whose
/// birthday it is.
String? personOf(Occurrence o) => o.event?.personId ?? o.task?.personId ?? o.member?.id;

/// The Family Calendar's chosen people and types. Within each, any chosen
/// one matches; both together must match. Nothing chosen means all.
@immutable
class FamilyCalendarFilters {
  const FamilyCalendarFilters({this.people = const {}, this.kinds = const {}});

  /// Family member ids.
  final Set<String> people;
  final Set<FamilyEventKind> kinds;

  bool get isEmpty => people.isEmpty && kinds.isEmpty;

  /// What belongs on the Family Calendar at all: anything for someone in
  /// the family, birthdays, and the Family category.
  static bool isFamily(Occurrence o, PlannerCategory? category) =>
      personOf(o) != null || category == PlannerCategory.family;

  /// The family items of [all] that pass the filters.
  List<Occurrence> apply(List<Occurrence> all, PlannerCategory? Function(Occurrence) categoryOf) => [
    for (final o in all)
      if (isFamily(o, categoryOf(o)) &&
          (people.isEmpty || people.contains(personOf(o))) &&
          (kinds.isEmpty || kinds.contains(FamilyEventKind.of(o, categoryOf(o)))))
        o,
  ];

  FamilyCalendarFilters toggledPerson(String id) => FamilyCalendarFilters(
    people: people.contains(id) ? ({...people}..remove(id)) : {...people, id},
    kinds: kinds,
  );

  FamilyCalendarFilters toggledKind(FamilyEventKind kind) => FamilyCalendarFilters(
    people: people,
    kinds: kinds.contains(kind) ? ({...kinds}..remove(kind)) : {...kinds, kind},
  );

  @override
  bool operator ==(Object other) =>
      other is FamilyCalendarFilters && setEquals(other.people, people) && setEquals(other.kinds, kinds);

  @override
  int get hashCode => Object.hash(Object.hashAllUnordered(people), Object.hashAllUnordered(kinds));
}

class FamilyCalendarFiltersController extends Notifier<FamilyCalendarFilters> {
  @override
  FamilyCalendarFilters build() => const FamilyCalendarFilters();

  void togglePerson(String id) => state = state.toggledPerson(id);

  void toggleKind(FamilyEventKind kind) => state = state.toggledKind(kind);

  void showAll() => state = const FamilyCalendarFilters();
}

final familyCalendarFiltersProvider =
    NotifierProvider<FamilyCalendarFiltersController, FamilyCalendarFilters>(
      FamilyCalendarFiltersController.new,
    );

/// The Family Calendar's own month, selected day and view (separate from
/// the Monthly page's).
final familyCalendarViewProvider = NotifierProvider<CalendarViewController, CalendarViewState>(
  CalendarViewController.new,
);

/// The Family Calendar, built from the Monthly page's parts.
final familyCalendarScope = CalendarScope(
  view: familyCalendarViewProvider,
  filter: (ref, all) {
    final filters = ref.watch(familyCalendarFiltersProvider);
    final colors = ref.watch(categoryColorsProvider);
    return filters.apply(all, (o) => categoryOf(o, colors));
  },
);
