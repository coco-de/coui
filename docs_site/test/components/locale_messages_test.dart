import 'package:html/parser.dart';
import 'package:test/test.dart';

import '../../tool/i18n/messages.dart';

void main() {
  test('English prose can move inline code and links without changing destinations or code', () {
    final doc = parse('<p><code>run()</code>을 쓰려면 <a href="/guide#설치">설치 안내</a>를 보세요.</p>');
    var nextId = 0;
    visitMessages(
      doc.body!,
      (value) => value,
      mark: (el) => el.attributes.putIfAbsent('data-lang-node', () => '${nextId++}'),
    );
    visitMessages(
      doc.body!,
      (source) => switch (source) {
        '⟦0:run()⟧을 쓰려면 ⟦1:설치 안내⟧를 보세요.' => 'See ⟦1:설치 안내⟧ before using ⟦0:run()⟧.',
        '설치 안내' => 'the installation guide',
        _ => throw StateError(source),
      },
    );
    final p = doc.querySelector('p')!;
    expect(p.text, 'See the installation guide before using run().');
    expect(p.attributes.containsKey('data-lang-inline'), isTrue);
    expect(p.children.map((child) => child.attributes['data-lang-slot']), ['1', '0']);
    expect(p.querySelector('a')!.attributes['href'], '/guide#설치');
    expect(p.querySelector('code')!.text, 'run()');
  });

  test('example code, language names and user input stay verbatim', () {
    final doc = parse('<pre><code>Text("저장")</code></pre><a translate="no">한국어</a><textarea>입력</textarea>');
    visitMessages(doc.body!, (source) => fail('Unexpected message $source'));
  });
}
