import 'package:coui_web/src/base/surface_refraction_host_stub.dart' as server;
import 'package:coui_web/src/internal/surface_dom_owner.dart';
import 'package:coui_web/src/internal/surface_dom_owner_stub.dart' as vm;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

void main() {
  testComponents('VM read rejects before consuming the actual mount guard', (
    tester,
  ) async {
    const base = Component.element(tag: 'button') as DomComponent;
    final owner = ownSurfaceDomComponent(base);
    tester.pumpComponent(owner);
    await tester.pump();
    final ownerElement = find.byComponent(owner).evaluate().single;
    final direct = <Element>[];
    ownerElement.visitChildElements(direct.add);
    expect(direct, hasLength(1));
    final root = direct.single as DomElement;
    expect(vm.kSupportsSurfaceDomRegistration, false);
    expect(root.renderObject.node, isNull);
    var guardCalled = false;
    expect(
      () => vm.readSurfaceDomCommit(
        ownerElement,
        root.component,
        Object(),
        0,
        () {
          guardCalled = true;
        },
      ),
      throwsA(
        isA<UnsupportedError>().having(
          (error) => error.message,
          'message',
          'Normal surface DOM registration is client-only.',
        ),
      ),
    );
    expect(guardCalled, false);
    expect(ownerElement.slot.target, same(root));
    // The rejected caller parameters never become a DOM acknowledgment.
  });

  test(
    'server settlement survives no-op lifecycle and rejects foreign tokens',
    () async {
      server.SurfaceRefractionHost.install();
      addTearDown(server.SurfaceRefractionHost.uninstall);
      final before = await server.SurfaceRefractionHost.whenSettled(
        timeout: Duration.zero,
      );
      expect(server.SurfaceRefractionHost.isCurrentSettlement(before), true);
      expect(server.SurfaceRefractionHost.isCurrentSettlement(Object()), false);
      server.SurfaceRefractionHost.uninstall();
      final after = await server.SurfaceRefractionHost.whenSettled(
        timeout: Duration.zero,
      );
      expect(after, same(before));
      expect(server.SurfaceRefractionHost.isCurrentSettlement(after), true);
      // The server has no client work; this is not a client frame receipt.
    },
  );
}
