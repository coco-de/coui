import 'package:coui_web/coui_web.dart';

/// Sample dashboard inside the theme editor. All chart inks come from the
/// surrounding preview so editing tokens updates the plots with the cards.
class ThemePreviewAnalytics extends StatefulComponent {
  const ThemePreviewAnalytics({required this.copy, super.key});

  final Map<String, String> copy;

  @override
  State<ThemePreviewAnalytics> createState() => _AnalyticsState();
}

const _thisYear = [18.4, 21.6, 20.3, 25.1, 27.4, 26.1, 30.4, 33.8, 32.6, 38.4, 41.7, 48.2];
const _lastYear = [14.1, 15.8, 17.2, 17.0, 19.6, 21.2, 20.5, 24.1, 25.0, 26.3, 28.9, 31.5];
const _pages = [
  (path: '/components', views: 9800, color: 'primary'),
  (path: '/tokens', views: 6300, color: 'secondary'),
  (path: '/theme-generator', views: 4400, color: 'tertiary'),
  (path: '/guides', views: 3200, color: 'info'),
  (path: '/', views: 2000, color: 'success'),
];

Component _svgTag(String tag, Map<String, String> attrs, [List<Component> children = const []]) =>
    Component.element(tag: tag, attributes: attrs, children: children);

/// Coordinates are normalized to the same 100 × 100 plot for lines and fills.
/// Horizontal cubic handles keep each segment inside its two sample values.
String _curve(List<double> values, double min, double max) {
  double y(double value) => 100 * (max - value) / (max - min);
  final step = 100 / (values.length - 1);
  final path = StringBuffer('M0 ${y(values.first)}');
  for (var i = 1; i < values.length; i++) {
    final x = i * step;
    final middle = x - step / 2;
    path.write(' C$middle ${y(values[i - 1])} $middle ${y(values[i])} $x ${y(values[i])}');
  }
  return path.toString();
}

Component _series(String id, String color, String path, {bool dashed = false}) => _svgTag(
  'g',
  {'color': color},
  [
    _svgTag('defs', {}, [
      _svgTag(
        'linearGradient',
        {'id': id, 'x1': '0%', 'y1': '0%', 'x2': '0%', 'y2': '100%'},
        [
          _svgTag('stop', {'offset': '0%', 'stop-color': 'currentColor', 'stop-opacity': '.29'}),
          _svgTag('stop', {'offset': '100%', 'stop-color': 'currentColor', 'stop-opacity': '.02'}),
        ],
      ),
    ]),
    _svgTag('path', {'d': '$path L100 100 H0 Z', 'fill': 'url(#$id)'}),
    _svgTag('path', {
      'd': path,
      'fill': 'none',
      'stroke': 'currentColor',
      'stroke-width': '2.4',
      'stroke-linecap': 'round',
      'vector-effect': 'non-scaling-stroke',
      if (dashed) 'stroke-dasharray': '5 4',
    }),
  ],
);

Component _plot(List<Component> children) => _svgTag('svg', {
  'viewBox': '0 0 100 100',
  'preserveAspectRatio': 'none',
  'aria-hidden': 'true',
}, children);

class _AnalyticsState extends State<ThemePreviewAnalytics> {
  int _months = 12;
  int? _page;
  String _label(String key) => component.copy[key]!;
  Component _text(String value) => Component.text(value);

  @override
  Component build(BuildContext context) => div(classes: 'te-analytics', [
    div(classes: 'te-kpis', [
      _kpi('users', '24,816', '+12.4%', const Icon(LucideIcons.eye), const [2, 3, 5, 4, 7, 6, 9, 11, 10, 13]),
      _kpi('revenue', r'$48.2k', '+8.1%', _text(r'$'), const [3, 5, 4, 7, 6, 9, 10, 9, 12, 15]),
      _kpi('conversion', '3.62%', '+0.4 pp', const Icon(LucideIcons.arrowUp), const [2, 5, 4, 7, 6, 9, 8, 11, 12, 14]),
      _kpi('rating', '4.8', '−0.1', const Icon(LucideIcons.star), const [12, 12, 7, 12, 10, 8, 6, 5, 3, 2]),
    ]),
    div(classes: 'te-charts', [_revenue(), _topPages()]),
  ]);

  Component _kpi(String key, String value, String change, Component icon, List<double> samples) {
    final rising = samples.last >= samples.first;
    return section(classes: 'te-preview-card te-kpi', [
      span(classes: 'te-kpi-icon', attributes: const {'aria-hidden': 'true'}, [icon]),
      div(classes: 'te-kpi-value', [
        strong([_text(value)]),
        h3([_text(_label(key))]),
      ]),
      div(classes: 'te-spark ${rising ? "te-positive" : "te-negative"}', [
        _plot([_series('te-fill-$key', 'inherit', _curve(samples, 0, 16))]),
        span([_text('${rising ? "↗" : "↘"} $change')]),
      ]),
    ]);
  }

  Component _revenue() {
    final start = 12 - _months;
    final years = [_thisYear.sublist(start), _lastYear.sublist(start)];
    String dollars(double value) => '\$${value.toStringAsFixed(1)}k';
    return section(classes: 'te-preview-card te-revenue', [
      div(classes: 'te-chart-head', [
        div([
          h3([_text(_label('revenueTrend'))]),
          p([_text(_label('revenueUnit'))]),
        ]),
        div(classes: 'te-periods', [
          for (final count in [6, 12])
            button(
              attributes: {'type': 'button', 'aria-pressed': '${_months == count}'},
              onClick: () => setState(() => _months = count),
              [_text(_label(count == 6 ? 'halfYear' : 'fullYear'))],
            ),
        ]),
      ]),
      div(
        classes: 'te-axes',
        attributes: const {'aria-hidden': 'true'},
        [
          div(classes: 'te-y-axis', [
            for (final tick in [50, 40, 30, 20, 10, 0]) span([_text('\$${tick}k')]),
          ]),
          div(classes: 'te-area-plot', [
            _plot([
              for (var y = 0; y <= 100; y += 20)
                _svgTag('line', {
                  'x1': '0',
                  'x2': '100',
                  'y1': '$y',
                  'y2': '$y',
                  'stroke': 'rgb(var(--coui-outline-variant))',
                  'vector-effect': 'non-scaling-stroke',
                }),
              _series('te-fill-current', 'rgb(var(--coui-primary))', _curve(years.first, 0, 50)),
              _series('te-fill-prior', 'rgb(var(--coui-tertiary))', _curve(years.last, 0, 50), dashed: true),
            ]),
            div(classes: 'te-x-axis', [
              for (var i = start; i < 12; i++) span([_text('${i + 1}'.padLeft(2, '0'))]),
            ]),
          ]),
        ],
      ),
      div(classes: 'te-series-key', [
        span([_text(_label('thisYear'))]),
        span([_text(_label('lastYear'))]),
      ]),
      details(classes: 'te-chart-data', [
        summary([_text(_label('monthlyData'))]),
        table([
          thead([
            tr([
              for (final key in ['monthColumn', 'thisYear', 'lastYear'])
                th(attributes: const {'scope': 'col'}, [_text(_label(key))]),
            ]),
          ]),
          tbody([
            for (var i = start; i < 12; i++)
              tr([
                th(attributes: const {'scope': 'row'}, [_text('${i + 1}')]),
                td([_text(dollars(_thisYear[i]))]),
                td([_text(dollars(_lastYear[i]))]),
              ]),
          ]),
        ]),
      ]),
    ]);
  }

  Component _topPages() {
    final total = _pages.fold(0, (sum, page) => sum + page.views);
    final selected = _page == null ? null : _pages[_page!];
    var offset = 0.0;
    final arcs = <Component>[];
    for (var i = 0; i < _pages.length; i++) {
      final slice = _pages[i];
      final percent = slice.views * 100 / total;
      arcs.add(
        _svgTag('circle', {
          'cx': '50',
          'cy': '50',
          'r': '39',
          'pathLength': '100',
          'fill': 'none',
          'stroke': 'rgb(var(--coui-${slice.color}))',
          'stroke-width': '17',
          'stroke-dasharray': '${percent - 1} ${101 - percent}',
          'stroke-dashoffset': '${-offset}',
          'opacity': _page == null || _page == i ? '1' : '.32',
        }),
      );
      offset += percent;
    }
    return section(classes: 'te-preview-card te-pages', [
      div(classes: 'te-chart-head', [
        div([
          h3([_text(_label('topPages'))]),
          p([_text(_label('monthlyViews'))]),
        ]),
      ]),
      div(classes: 'te-ring', [
        _svgTag(
          'svg',
          {'viewBox': '0 0 100 100', 'aria-hidden': 'true'},
          [
            _svgTag('g', {'transform': 'rotate(-90 50 50)'}, arcs),
          ],
        ),
        div(
          classes: 'te-ring-value',
          attributes: const {'aria-live': 'polite'},
          [
            strong([_text('${((selected?.views ?? total) / 1000).toStringAsFixed(1)}k')]),
            span([_text(selected?.path ?? _label('viewsUnit'))]),
          ],
        ),
      ]),
      div(classes: 'te-page-key', [
        for (var i = 0; i < _pages.length; i++)
          button(
            attributes: {'type': 'button', 'aria-pressed': '${_page == i}'},
            onClick: () => setState(() => _page = _page == i ? null : i),
            [
              span(
                attributes: {
                  'class': 'te-page-dot',
                  'style': 'background:rgb(var(--coui-${_pages[i].color}))',
                  'aria-hidden': 'true',
                },
                [],
              ),
              span([_text(_pages[i].path)]),
              span(classes: 'te-page-share', [_text('${(_pages[i].views * 100 / total).toStringAsFixed(1)}%')]),
            ],
          ),
      ]),
    ]);
  }
}
