import 'package:flutter_test/flutter_test.dart';
import 'package:moocare/design/design_book.dart';
import 'package:moocare/features/flows.dart';
import 'package:moocare/features/session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all 100 routes have distinct Lightmode and Darkmode artwork', () async {
    final book = await DesignBook.load();
    expect(book.screens, hasLength(100));
    final ids = <String>{};
    final keys = book.screens.map((item) => item.key).toSet();
    expect(keys, hasLength(100));
    for (final screen in book.screens) {
      for (final dark in [false, true]) {
        expect(ids.add(screen.idFor(dark)), isTrue);
        final frame = await book.frame(screen, dark);
        expect(frame.width, inInclusiveRange(370, 380));
        expect(frame.height, greaterThan(800));
        expect(
          frame.labels.where((item) => item.text.trim().isNotEmpty),
          isNotEmpty,
        );
        for (final control in controlsFor(screen, frame)) {
          if (!control.field && !control.action.startsWith('@')) {
            expect(
              keys,
              contains(control.action),
              reason: '${screen.key}: ${control.label}',
            );
          }
        }
      }
    }
    expect(ids, hasLength(200));
  });

  test('normal entry points reach sign-in and the main modules', () async {
    final book = await DesignBook.load();
    Future<Map<String, String>> actions(String id) async {
      final spec = book[id];
      final frame = await book.frame(spec, false);
      return Map.fromEntries(
        controlsFor(
          spec,
          frame,
        ).map((item) => MapEntry(item.label.toLowerCase(), item.action)),
      );
    }

    expect((await actions('01'))['sign in'], '17');
    expect((await actions('17'))['password'], 'field:password');
    expect((await actions('17'))['sign in'], '@login');
    expect((await actions('20'))['calendar'], '37');
    expect((await actions('20'))['community'], '84');
    expect((await actions('20'))['account'], '97');
    expect((await actions('38'))['run'], '39');
    expect((await actions('38'))['meal'], '42');
    expect((await actions('38'))['doctor'], '55');
    expect((await actions('38'))['water'], '81');
    expect((await actions('60'))['confirm booking'], '@appointment');
    expect((await actions('89'))['type a message'], 'field:message');
  });

  test('session preserves navigation, preferences and local actions', () {
    final session = Session();
    addTearDown(session.dispose);
    session.open('20', reset: true);
    session.open('38');
    session.open('81');
    session.setDark(true);
    session.addWater();
    expect(session.water, 1000);
    session.back();
    expect(session.page, '38');
    session.startRun();
    expect(session.page, '40');
    expect(session.running, isTrue);
    session.toggleRun();
    expect(session.running, isFalse);
    session.finishRun();
    expect(session.page, '92');
    session.setValue('message', 'Hello!');
    session.sendMessage();
    expect(session.messages, ['Hello!']);
    session.signOut();
    expect(session.messages, isEmpty);
    expect(session.page, '01');
    expect(session.dark, isTrue);
  });
}
