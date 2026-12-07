// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `rich-editor`, by variant.
String richEditorCode(String? variant) {
  return switch (variant) {
    'image' => _richEditorImageExample,
    'max-length' => _richEditorMaxLengthExample,
    'no-toolbar' => _richEditorNoToolbarExample,
    _ => _richEditorDefaultExample,
  };
}

// rich_editor/rich_editor_image_example.dart
const _richEditorImageExample = r'''
class RichEditorImageExample extends StatefulComponent {
  const RichEditorImageExample({super.key});

  @override
  State<RichEditorImageExample> createState() => _RichEditorImageExampleState();
}

class _RichEditorImageExampleState extends State<RichEditorImageExample> {
  // A stand-in for the server's storage: address -> file. Nothing leaves
  // the page, so the example works offline.
  final Map<String, Uint8List> _server = {};
  var _alive = true;

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  Future<String> _upload(CoreRichEditorImageFile file) async {
    // Pretend the network takes a moment.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final url = 'data:${file.mimeType};base64,${base64Encode(file.bytes)}';
    if (_alive) setState(() => _server[url] = file.bytes);
    return url;
  }

  Future<void> _delete(String url) async {
    if (_alive) setState(() => _server.remove(url));
  }

  @override
  Component build(BuildContext context) {
    return div(
      [
        RichEditor(
          placeholder: '댓글을 입력해 주세요',
          initialValue: '## 사진 추가\n\n이미지 버튼을 눌러 파일을 골라 보세요.',
          // The demo keeps each file inside the Markdown, so keep it small.
          maxImageBytes: 1024 * 1024,
          onImageUpload: _upload,
          onImageDelete: _delete,
        ),
        const Gap.space8(),
        Text(
          '데모 서버: 파일 ${_server.length}개 · 지운 이미지는 10초 뒤 서버에서도 지워져요.',
        ).bodySmall.onSurfaceVariant,
      ],
      classes: 'flex flex-col w-full',
    );
  }
}''';

// rich_editor/rich_editor_max_length_example.dart
const _richEditorMaxLengthExample = '''
class RichEditorMaxLengthExample extends StatelessComponent {
  const RichEditorMaxLengthExample({super.key});

  @override
  Component build(BuildContext context) {
    return RichEditor(
      placeholder: '댓글을 입력해 주세요',
      maxLength: 140,
      initialValue:
          '**짧게 써 주세요.** 140자 이내의 답글은 '
          '알림 미리보기에서 바로 다 보여요.',
    );
  }
}''';

// rich_editor/rich_editor_no_toolbar_example.dart
const _richEditorNoToolbarExample = '''
class RichEditorNoToolbarExample extends StatelessComponent {
  const RichEditorNoToolbarExample({super.key});

  @override
  Component build(BuildContext context) {
    return RichEditor(
      placeholder: '댓글을 입력해 주세요',
      showToolbar: false,
      initialValue: '툴바가 없어도 **단축키**와 `Markdown` 문법은 그대로 쓸 수 있어요.',
    );
  }
}''';

// rich_editor/rich_editor_default_example.dart
const _richEditorDefaultExample = r'''
class RichEditorDefaultExample extends StatelessComponent {
  const RichEditorDefaultExample({super.key});

  @override
  Component build(BuildContext context) {
    return RichEditor(
      placeholder: '댓글을 입력해 주세요',
      initialValue:
          '## 리뷰 메모\n'
          '\n'
          '**좋아요!** 작은 수정 두 가지만 부탁해요.\n'
          '\n'
          '- 툴바 그룹 이름 바꾸기\n'
          '- 빠진 툴팁 추가하기\n'
          '\n'
          '> CI가 통과하면 배포해 주세요.',
    );
  }
}''';
