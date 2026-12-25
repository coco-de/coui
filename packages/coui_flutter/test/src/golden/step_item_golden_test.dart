import 'package:alchemist/alchemist.dart';
import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/golden_test_app.dart';

// Every status on both variants, with the glyph on the row and the numbered
// circle on the card, in both brightnesses.

Widget _items(CoreStepItemVariant variant) {
  final isCard = variant == CoreStepItemVariant.card;

  return SizedBox(
    width: 320,
    child: Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        for (final (index, status) in CoreStepStatus.values.indexed)
          StepItem(
            variant: variant,
            stepNumber: isCard ? index + 1 : null,
            title: '팀원 초대하기 ${status.name}',
            description: isCard ? '초대받은 사람은 바로 의견을 남길 수 있습니다.' : null,
            trailing: '1m 12s',
            status: status,
          ),
      ],
    ),
  );
}

void main() {
  group('StepItem Golden', () {
    for (final (name, preset) in [
      ('light', CoreThemePresets.light),
      ('dark', CoreThemePresets.dark),
    ]) {
      final theme = ThemeData.fromCore(preset);
      goldenTest(
        'variants and statuses — $name',
        fileName: 'step_item_$name',
        builder: () => GoldenTestGroup(
          scenarioConstraints: const BoxConstraints(maxWidth: 360),
          children: [
            for (final variant in CoreStepItemVariant.values)
              GoldenTestScenario(
                name: '${variant.name} ($name)',
                child: buildGoldenTestApp(_items(variant), theme: theme),
              ),
          ],
        ),
      ).ignore();
    }
  });
}
