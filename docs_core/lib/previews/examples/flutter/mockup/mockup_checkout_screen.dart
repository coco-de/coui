import 'package:coui_flutter/coui_flutter.dart';

/// A mobile order screen for comparing the same content across device profiles.
class MockupCheckoutScreen extends StatefulWidget {
  const MockupCheckoutScreen({super.key});

  @override
  State<MockupCheckoutScreen> createState() => _CheckoutState();
}

class _CheckoutState extends State<MockupCheckoutScreen> {
  bool purchased = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget amount(String label, String value) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      children: [Text(label).bodySmall.onSurfaceVariant, Text(value).labelLarge.onSurface],
    );
    return ColoredBox(
      color: colors.surface.toValue(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text(purchased ? '주문 완료' : '주문 확인').titleLarge.onSurface,
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer.toValue(),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.file),
                        const Gap.space8(),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('데일리 노트').titleSmall.onSurface,
                              Text('네이비 · 1개').bodySmall.onSurfaceVariant,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  amount('상품 금액', '12,000원'),
                  amount('배송비', '무료'),
                  const Divider(),
                  amount('결제 금액', '12,000원'),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Button(
              variant: .primary,
              expanded: true,
              onPressed: () => setState(() => purchased = !purchased),
              child: Text(purchased ? '다시 보기' : '구매하기'),
            ),
          ),
        ],
      ),
    );
  }
}
