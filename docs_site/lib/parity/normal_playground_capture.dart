/// Separate embedded entry island. The default site and pure-O1 entry do not
/// import it. Every environment calls the normal source factory once.
library;

import 'package:coui_web/coui_web.dart';
import 'package:docs_core/internal/preview/web_scene.dart' show docsSceneHost;

import '../components/docs_playground.dart';
import 'normal_playground_publisher.dart';
import 'normal_playground_publisher_server.dart' if (dart.library.js_interop) 'normal_playground_publisher_client.dart';
import 'normal_playground_source.dart';

@client
class NormalPlaygroundCapture extends StatefulComponent {
  const NormalPlaygroundCapture({required this.payload, super.key});
  final String payload;

  @override
  State<NormalPlaygroundCapture> createState() => _NormalPlaygroundCaptureState();
}

class _NormalPlaygroundCaptureState extends State<NormalPlaygroundCapture> {
  late final NormalPlaygroundSource _source;
  late final DocsPlayground _normal;
  late final div _capture;
  late final String _sourcePayload;
  NormalPlaygroundPublisher? _publisher;

  @override
  void initState() {
    super.initState();
    _sourcePayload = component.payload;
    _source = NormalPlaygroundSource.parse(component.payload);
    _normal = _source.build();
    final host = docsSceneHost(_source.scene, _normal);
    _capture = div(
      [host],
      attributes: {'data-parity-key': _source.entryKey},
      styles: Styles(raw: {'display': 'flex', 'width': '${_source.captureAvailableWidthPx}px'}),
    );
    if (kIsWeb) {
      context.binding.addPostFrameCallback(() {
        if (!mounted) return;
        _publisher = publishNormalPlayground(
          source: _source,
          declaration: _normal,
          root: context as Element,
          capture: _capture,
        );
      });
    }
  }

  @override
  Component build(BuildContext context) {
    _source.requireCurrent(result: _normal);
    if (component.payload != _sourcePayload) {
      throw StateError('NORMAL_PLAYGROUND_CAPTURE_INPUT_REPLACED');
    }
    return _capture;
  }

  @override
  void dispose() {
    _publisher?.dispose();
    super.dispose();
  }
}
