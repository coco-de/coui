// Exercise the search input's real DOM keydown handler in Chrome.
@TestOn('browser')
library;

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

void main() {
  testClient('Command leaves selection, navigation and dismissal to the IME', (
    tester,
  ) async {
    final selected = <String>[];
    final scopes = <String?>[];
    var dismissed = false;
    tester.pumpComponent(
      CoUIWeb(
        theme: .coui,
        child: Command(
          groups: const [
            CoreCommandGroup<Component>(
              items: [
                CoreCommandItem(value: 'a', label: 'Alpha'),
                CoreCommandItem(value: 'b', label: 'Beta'),
              ],
            ),
          ],
          scopes: const [CoreCommandScope(value: 'actions', label: 'Actions')],
          onSelect: selected.add,
          onScopeChanged: scopes.add,
          onDismiss: () => dismissed = true,
        ),
      ),
    );
    await pumpEventQueue();

    final input = web.document.querySelector('input')!;
    bool press(String key, {bool composing = false, int keyCode = 0}) =>
        input.dispatchEvent(
          web.KeyboardEvent(
            'keydown',
            web.KeyboardEventInit(
              key: key,
              keyCode: keyCode,
              isComposing: composing,
              bubbles: true,
              cancelable: true,
            ),
          ),
        );

    // dispatchEvent returns false when the application prevents the default.
    final commit = press('Enter', composing: true);
    expect(selected, isEmpty, reason: 'IME commit must not run a command');
    expect(commit, isTrue);
    for (final key in ['ArrowDown', 'ArrowRight', 'Escape']) {
      expect(press(key, composing: true), isTrue, reason: key);
    }
    expect(press('Enter', keyCode: 229), isTrue);
    await pumpEventQueue();
    expect(selected, isEmpty);
    expect(scopes, isEmpty);
    expect(dismissed, isFalse);

    // The first row should still be highlighted when composition ends.
    expect(press('Enter'), isFalse);
    expect(selected, ['a']);
    expect(press('ArrowDown'), isFalse);
    await pumpEventQueue();
    expect(press('Enter'), isFalse);
    expect(selected, ['a', 'b']);
    expect(press('ArrowRight'), isFalse);
    expect(scopes, ['actions']);
    expect(press('Escape'), isFalse);
    expect(dismissed, isTrue);
  });
}
