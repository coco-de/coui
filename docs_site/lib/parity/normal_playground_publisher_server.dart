import 'package:jaspr/jaspr.dart';
import 'package:jaspr/dom.dart' show div;

import '../components/docs_playground.dart';
import 'normal_playground_publisher.dart';
import 'normal_playground_source.dart';

/// SSR has no client route to publish. This never supplies a fallback witness.
NormalPlaygroundPublisher publishNormalPlayground({
  required NormalPlaygroundSource source,
  required DocsPlayground declaration,
  required Element root,
  required div capture,
}) => throw UnsupportedError('A normal Playground client mount is required.');
