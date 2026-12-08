import '../../../../tool/parity/src/model/property_field.dart';
import 'docs_capture_surface.dart';
import 'docs_capture_padding.dart';
import 'docs_button_consumed_sample.dart';

/// Legacy concrete API; channel ownership/currentness is unchanged below it.
final class NativeDocsCaptureSample {
  NativeDocsCaptureSample._(this.surface, this.padding, this._consumed);

  factory NativeDocsCaptureSample.read(
    NativeDocsCaptureSurface surface, {
    required NativeDocsCapturePadding padding,
  }) => NativeDocsCaptureSample._(
    surface,
    padding,
    NativeButtonConsumedSample.read(surface, padding: padding),
  );

  final NativeDocsCaptureSurface surface;
  final NativeDocsCapturePadding padding;
  final NativeButtonConsumedSample _consumed;
  Map<PropertyField, Object> get values => _consumed.values;
  Map<PropertyField, String> get unproved => _consumed.unproved;
  Map<String, Object?> get raw => _consumed.raw;
  void requireCurrent() => _consumed.requireCurrent();
}
