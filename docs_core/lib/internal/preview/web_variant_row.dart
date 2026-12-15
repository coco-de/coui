import 'package:coui_web/coui_web.dart';
import 'package:jaspr_content/jaspr_content.dart';

import 'web_stage.dart';

/// The normal whole VariantRow, shared by the site and its client capture.
Component buildWebDocsVariantRow(ElementNode node, NodesBuilder builder) {
  final name = node.attributes['name'];
  final body = node.children;
  // `wide` — 화면 폭 막대처럼 좁은 칸에서 버튼이 한 글자씩 꺾이는 컴포넌트는
  // 무대 칸을 넓힌다.
  final wide = node.attributes.containsKey('wide');
  return div(
    classes:
        'docs-variant-row${wide ? ' docs-variant-row--wide' : ''} not-content',
    [
      buildWebDocsStage(node.attributes, compact: true),
      div(classes: 'docs-variant-text', [
        if (name != null)
          code(classes: 'docs-variant-name', [Component.text(name)]),
        if (body != null && body.isNotEmpty)
          div(classes: 'docs-variant-body content', [builder.build(body)]),
      ]),
    ],
  );
}
