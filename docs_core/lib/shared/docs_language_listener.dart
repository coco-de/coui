import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// Rebuild a hydrated island in place when the document switches locale.
mixin DocsLanguageListener<T extends StatefulComponent> on State<T> {
  void Function()? _removeLanguageListener;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    final listener = ((web.Event event) => setState(() {})).toJS;
    web.document.addEventListener('docs-language-change', listener);
    _removeLanguageListener = () => web.document.removeEventListener('docs-language-change', listener);
  }

  @override
  void dispose() {
    _removeLanguageListener?.call();
    super.dispose();
  }
}
