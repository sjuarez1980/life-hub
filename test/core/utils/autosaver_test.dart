import 'package:flutter_test/flutter_test.dart';
import 'package:life_hub/core/utils/autosaver.dart';

void main() {
  // A short delay keeps the tests quick with real timers.
  const delay = Duration(milliseconds: 40);
  Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

  test('the default pause is 600 ms', () {
    expect(Autosaver.defaultDelay, const Duration(milliseconds: 600));
  });

  test('saves once, with the last value, after typing pauses', () async {
    final saved = <String>[];
    final saver = Autosaver<String>(
      save: (v) async => saved.add(v),
      delay: delay,
    );
    saver
      ..changed('G')
      ..changed('Ga')
      ..changed('Gate');
    expect(saver.pending, isTrue);
    await wait(20);
    saver.changed('Gate code');
    await wait(20);
    expect(saved, isEmpty, reason: 'still typing');
    await wait(60);
    expect(saved, ['Gate code']);
    expect(saver.pending, isFalse);
  });

  test('flush saves straight away, and nothing twice', () async {
    final saved = <String>[];
    final saver = Autosaver<String>(
      save: (v) async => saved.add(v),
      delay: delay,
    );
    saver.changed('Leaving now');
    await saver.flush();
    expect(saved, ['Leaving now']);
    await wait(80);
    await saver.dispose();
    expect(saved, ['Leaving now']);
  });

  test('saves run one at a time, in order', () async {
    final events = <String>[];
    final saver = Autosaver<String>(
      delay: delay,
      save: (v) async {
        events.add('start $v');
        await wait(30);
        events.add('end $v');
      },
    );
    saver.changed('one');
    final first = saver.flush();
    saver.changed('two');
    await saver.flush();
    await first;
    expect(events, ['start one', 'end one', 'start two', 'end two']);
  });

  test('a failed save does not stop the next one', () async {
    final saved = <String>[];
    final saver = Autosaver<String>(
      delay: delay,
      save: (v) async {
        if (v == 'bad') throw StateError('disk full');
        saved.add(v);
      },
    );
    saver.changed('bad');
    await expectLater(saver.flush(), throwsStateError);
    saver.changed('good');
    await saver.flush();
    expect(saved, ['good']);
  });
}
