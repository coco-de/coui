import 'package:coui_web/coui_web.dart';

/// A mobile order screen for comparing the same content across device profiles.
class MockupCheckoutScreen extends StatefulComponent {
  const MockupCheckoutScreen({super.key});

  @override
  State<MockupCheckoutScreen> createState() => _CheckoutState();
}

class _CheckoutState extends State<MockupCheckoutScreen> {
  bool purchased = false;

  @override
  Component build(BuildContext context) {
    Component amount(String label, String value) => div(classes: 'flex flex-wrap justify-between gap-2', [
      Text(label).bodySmall.onSurfaceVariant,
      Text(value).labelLarge.onSurface,
    ]);
    return div(classes: 'flex h-full min-h-0 w-full flex-col bg-surface text-start', [
      div(classes: 'flex min-h-0 flex-1 flex-col gap-3 overflow-y-auto p-4', [
        Text(purchased ? '주문 완료' : '주문 확인').titleLarge.onSurface,
        div(classes: 'flex shrink-0 items-center gap-3 rounded-xl bg-surface-container p-3', [
          const Icon(LucideIcons.file),
          div(classes: 'flex min-w-0 flex-col', [
            Text('데일리 노트').titleSmall.onSurface,
            Text('네이비 · 1개').bodySmall.onSurfaceVariant,
          ]),
        ]),
        amount('상품 금액', '12,000원'),
        amount('배송비', '무료'),
        const Divider(),
        amount('결제 금액', '12,000원'),
      ]),
      div(classes: 'shrink-0 px-4 py-2', [
        Button(
          variant: .primary,
          expanded: true,
          onPressed: () => setState(() => purchased = !purchased),
          child: Text(purchased ? '다시 보기' : '구매하기'),
        ),
      ]),
    ]);
  }
}
