import 'package:life_hub/core/dates.dart';

/// Ages and birthdays, worked out from a stored birthday (an age is never
/// stored, so it is always right).
///
/// Someone born on February 29 turns a year older on March 1 in years
/// without a February 29.
abstract final class FamilyDates {
  /// Whole years from [birthday] to [today]; null when the birthday is
  /// after today.
  static int? ageOn(LocalDate birthday, LocalDate today) {
    if (birthday.isAfter(today)) return null;
    final hadBirthday =
        today.month > birthday.month ||
        (today.month == birthday.month && today.day >= birthday.day);
    return today.year - birthday.year - (hadBirthday ? 0 : 1);
  }

  /// The birthday in [year]: March 1 for February 29 in other years.
  static LocalDate birthdayIn(LocalDate birthday, int year) {
    if (birthday.month == 2 && birthday.day == 29 && !_leap(year)) {
      return LocalDate(year, 3, 1);
    }
    return LocalDate(year, birthday.month, birthday.day);
  }

  /// The next birthday on or after [today].
  static LocalDate nextBirthday(LocalDate birthday, LocalDate today) {
    final thisYear = birthdayIn(birthday, today.year);
    return thisYear.isBefore(today)
        ? birthdayIn(birthday, today.year + 1)
        : thisYear;
  }

  /// Days from [today] to the next birthday (0 on the day).
  static int daysToBirthday(LocalDate birthday, LocalDate today) =>
      nextBirthday(
        birthday,
        today,
      ).toUtcMidnight().difference(today.toUtcMidnight()).inDays;

  /// "Age 10", "Age 1", or "Under 1" for a baby.
  static String ageLabel(int age) => age == 0 ? 'Under 1' : 'Age $age';

  static bool _leap(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
}
