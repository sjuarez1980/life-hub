import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/dates.dart';
import 'package:life_hub/features/family/domain/family_logic.dart';

void main() {
  final born = LocalDate(2016, 3, 9);

  group('age', () {
    test('goes up on the birthday itself, not the day before', () {
      expect(FamilyDates.ageOn(born, LocalDate(2026, 3, 8)), 9);
      expect(FamilyDates.ageOn(born, LocalDate(2026, 3, 9)), 10);
      expect(FamilyDates.ageOn(born, LocalDate(2026, 3, 10)), 10);
    });

    test(
      'a later month, or the same month and an earlier day, are told apart',
      () {
        expect(FamilyDates.ageOn(born, LocalDate(2026, 2, 28)), 9);
        expect(FamilyDates.ageOn(born, LocalDate(2026, 4, 1)), 10);
        expect(FamilyDates.ageOn(born, LocalDate(2026, 12, 31)), 10);
        expect(FamilyDates.ageOn(born, LocalDate(2027, 1, 1)), 10);
      },
    );

    test(
      'a baby is 0 until their first birthday; a future birthday has no age',
      () {
        expect(
          FamilyDates.ageOn(LocalDate(2026, 6, 1), LocalDate(2026, 6, 1)),
          0,
        );
        expect(
          FamilyDates.ageOn(LocalDate(2026, 6, 1), LocalDate(2027, 5, 31)),
          0,
        );
        expect(
          FamilyDates.ageOn(LocalDate(2026, 6, 1), LocalDate(2027, 6, 1)),
          1,
        );
        expect(
          FamilyDates.ageOn(LocalDate(2026, 12, 6), LocalDate(2026, 12, 5)),
          isNull,
        );
        expect(FamilyDates.ageLabel(0), 'Under 1');
        expect(FamilyDates.ageLabel(10), 'Age 10');
      },
    );

    test('born on February 29: a year older on March 1 in other years', () {
      final leapling = LocalDate(2012, 2, 29);
      expect(FamilyDates.ageOn(leapling, LocalDate(2026, 2, 28)), 13);
      expect(FamilyDates.ageOn(leapling, LocalDate(2026, 3, 1)), 14);
      expect(FamilyDates.ageOn(leapling, LocalDate(2028, 2, 28)), 15);
      expect(FamilyDates.ageOn(leapling, LocalDate(2028, 2, 29)), 16);
    });

    test('New Year\'s Eve and New Year\'s Day birthdays', () {
      final eve = LocalDate(2015, 12, 31);
      expect(FamilyDates.ageOn(eve, LocalDate(2026, 12, 30)), 10);
      expect(FamilyDates.ageOn(eve, LocalDate(2026, 12, 31)), 11);
      final newYear = LocalDate(2016, 1, 1);
      expect(FamilyDates.ageOn(newYear, LocalDate(2026, 12, 31)), 10);
      expect(FamilyDates.ageOn(newYear, LocalDate(2027, 1, 1)), 11);
    });
  });

  group('next birthday', () {
    test('today counts; once it has passed, next year', () {
      expect(
        FamilyDates.nextBirthday(born, LocalDate(2026, 3, 9)),
        LocalDate(2026, 3, 9),
      );
      expect(
        FamilyDates.nextBirthday(born, LocalDate(2026, 3, 10)),
        LocalDate(2027, 3, 9),
      );
      expect(FamilyDates.daysToBirthday(born, LocalDate(2026, 3, 9)), 0);
      expect(FamilyDates.daysToBirthday(born, LocalDate(2026, 3, 8)), 1);
      expect(FamilyDates.daysToBirthday(born, LocalDate(2026, 3, 10)), 364);
    });

    test('February 29 falls on March 1 in other years', () {
      final leapling = LocalDate(2012, 2, 29);
      expect(
        FamilyDates.nextBirthday(leapling, LocalDate(2026, 1, 1)),
        LocalDate(2026, 3, 1),
      );
      expect(
        FamilyDates.nextBirthday(leapling, LocalDate(2027, 12, 1)),
        LocalDate(2028, 2, 29),
      );
    });
  });
}
