import 'package:coui_web/coui_web.dart';
import 'package:docs_core/shared/docs_language_listener.dart';
import 'package:docs_core/shared/docs_locale.dart';

import '../i18n/site_strings.dart';
import 'theme_preview_analytics.dart';

/// Sample workspace activity. Changes stay in the preview while the editor
/// changes CSS tokens around it.
@client
class ThemePreviewActivity extends StatefulComponent {
  const ThemePreviewActivity({super.key});

  @override
  State<ThemePreviewActivity> createState() => _ThemePreviewActivityState();
}

class _ThemePreviewActivityState extends State<ThemePreviewActivity> with DocsLanguageListener<ThemePreviewActivity> {
  static const _tasks = ['review', 'keyboard', 'translate', 'publish'];
  final _done = {'review', 'keyboard'};
  int _period = 0;

  @override
  Component build(BuildContext context) {
    final copy = siteStrings.previewGallery;
    final weekly = _period == 0;
    final visits = weekly ? [116, 158, 145, 197, 183, 224, 261] : [974, 1156, 1088, 1284];
    final start = weekly ? DateTime.utc(2026, 12, 1) : DateTime.utc(2026, 11, 16);
    final points = List.generate(visits.length, (index) {
      final date = start.add(Duration(days: index * (weekly ? 1 : 7)));
      return CoreTrendPoint(
        date: date,
        value: visits[index].toDouble(),
        label: '${date.month}/${date.day}',
        valueLabel: visits[index].toString(),
      );
    });
    return CoUIWeb(
      theme: ThemeData.coui,
      locale: Locale(docsLanguageCode),
      child: div(classes: 'te-activity-gallery', [
        ThemePreviewAnalytics(copy: copy),
        div(classes: 'te-gallery-row', [
          section(classes: 'te-preview-card te-activity', [
            h3([Component.text(copy['visits']!)]),
            strong(classes: 'te-metric', [Component.text(weekly ? '1,284' : '4,502')]),
            TrendChart(
              semanticLabel: copy['visits'],
              points: points,
              variant: weekly ? CoreTrendChartVariant.line : CoreTrendChartVariant.bar,
              periods: [copy['week']!, copy['month']!],
              selectedPeriodIndex: _period,
              onPeriodChanged: (period) => setState(() => _period = period),
              trendChartStyle: const CoreTrendChartStyle(plotHeight: CoreSpace.space96),
            ),
          ]),
          section(classes: 'te-preview-card te-release', [
            h3(id: 'te-release-title', [Component.text(copy['release']!)]),
            div(classes: 'te-release-progress', [
              Progress(
                value: _done.length / _tasks.length,
                segments: _tasks.length,
                attributes: const {'aria-labelledby': 'te-release-title'},
              ),
              span(attributes: const {'aria-live': 'polite'}, [Component.text('${_done.length} / ${_tasks.length}')]),
            ]),
            div(classes: 'te-task-list', [
              for (final task in _tasks)
                Checkbox(
                  checked: _done.contains(task),
                  label: copy[task],
                  onChanged: (checked) => setState(() {
                    if (checked == true) {
                      _done.add(task);
                    } else {
                      _done.remove(task);
                    }
                  }),
                ),
            ]),
          ]),
        ]),
      ]),
    );
  }
}
