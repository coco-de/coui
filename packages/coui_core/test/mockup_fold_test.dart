// The fold rules both platforms read for `MockupFoldable`: which screen is
// lit at an angle, what the app on it is told, and where every part of the
// device is drawn. The poses are a table (`test/fixtures/
// mockup_fold_vectors.json`) derived corner by corner with plain
// trigonometry, independently of the matrices under test, and the Flutter and
// Web transports read the same table.
import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

const String _kVectorsPath = 'test/fixtures/mockup_fold_vectors.json';

/// A projected corner may differ from the table by rounding only: the table
/// keeps six decimals.
const double _kTolerance = 1e-5;

Map<String, dynamic> _readVectors() =>
    jsonDecode(File(_kVectorsPath).readAsStringSync()) as Map<String, dynamic>;

CoreMockupFoldPart _part(CoreMockupFoldPose pose, String name) =>
    switch (name) {
      'innerRight' => pose.innerRight,
      'innerLeft' => pose.innerLeft,
      'cover' => pose.cover,
      'edgeLeft' => pose.edgeLeft,
      'edgeRight' => pose.edgeRight,
      _ => throw ArgumentError.value(name, 'name', 'not a part'),
    };

void main() {
  final doc = _readVectors();
  final geometry = doc['geometry'] as Map<String, dynamic>;
  final width = (geometry['width'] as num).toDouble();
  final height = (geometry['height'] as num).toDouble();
  final thickness = (geometry['thickness'] as num).toDouble();
  final perspective = (geometry['perspective'] as num).toDouble();
  final vectors = (doc['vectors'] as List<dynamic>)
      .cast<Map<String, dynamic>>();

  CoreMockupFoldPose poseAt(double angle) => CoreMockupFoldPose.compute(
    angle: angle,
    width: width,
    height: height,
    thickness: thickness,
    perspective: perspective,
  );

  /// The box each part's corners are the corners of.
  ({double width, double height}) boxOf(String name) => switch (name) {
    'cover' => (width: width / 2, height: height),
    'edgeLeft' || 'edgeRight' => (width: thickness, height: height),
    _ => (width: width, height: height),
  };

  test(
    'glass reflections follow the leaves and fade continuously at contact',
    () {
      final model = MockupProfiles.iphoneDuo;
      for (final rotation in [
        MockupRotation.portrait,
        MockupRotation.landscapeLeft,
      ]) {
        final profile = MockupProfileSelection(
          model: model,
          condition: model.defaultCondition.copyWith(rotation: rotation),
        );
        final inner = profile.resolve(foldAngle: 180);
        final cover = profile.resolve(foldAngle: 0);
        MockupFoldOptics optics(double angle) => poseAt(angle).optics(
          innerViewport: inner,
          coverViewport: cover,
          coverWidth: width / 2,
          showCamera: false,
        );
        final mid = optics(110);
        final near = optics(179);
        expect(mid.leftReflection!.opacity, greaterThan(.04));
        expect(mid.rightReflection!.start, isNot(mid.leftReflection!.start));
        expect(near.rightReflection!.opacity, lessThan(.005));
        expect(optics(180).rightReflection, isNull);
        expect(optics(0).coverReflection, isNull);
      }
    },
  );

  test('folding rail keys keep their native length at every preview scale', () {
    for (final (model, lengths) in [
      (MockupProfiles.iphoneDuo, [104.0, 62.0]),
      (MockupProfiles.galaxyZFold7, [64.0, 38.0]),
      (MockupProfiles.galaxyZFlip7, [64.0, 38.0]),
    ]) {
      for (final rotation in [
        MockupRotation.portrait,
        MockupRotation.landscapeLeft,
      ]) {
        final viewport = MockupProfileSelection(
          model: model,
          condition: model.defaultCondition.copyWith(rotation: rotation),
        ).resolve(foldAngle: 180);
        for (final scale in [.25, 1.0, 2.0]) {
          final across = viewport.hasHorizontalHinge
              ? viewport.bodyHeight
              : viewport.bodyWidth;
          final along = viewport.hasHorizontalHinge
              ? viewport.bodyWidth
              : viewport.bodyHeight;
          final pose = CoreMockupFoldPose.compute(
            angle: 180,
            width: across * scale,
            height: along * scale,
            thickness: 8 * scale,
            perspective:
                1000000000, // Front elevation without perspective shortening.
          );
          final keys = pose.sideButtonOutlines(
            innerViewport: viewport,
            clamshell: model.horizontalHinge,
          );
          expect(keys, hasLength(2));
          for (final (i, key) in keys.indexed) {
            final coords =
                key.map((p) => model.horizontalHinge ? p.x : p.y).toList()
                  ..sort();
            expect(
              (coords.last - coords.first) / scale,
              closeTo(lengths[i], 1e-5),
              reason: '${model.label} $rotation at $scale',
            );
          }
        }
      }
    }
  });

  group('CoreMockupFold — the rules read from the angle', () {
    test('the table is not empty and covers both ends', () {
      final angles = [for (final v in vectors) (v['angle'] as num).toDouble()];
      expect(angles, containsAll([CoreMockupFold.closed, CoreMockupFold.flat]));
      expect(angles, contains(CoreMockupFold.halfOpen));
    });

    for (final vector in vectors) {
      final angle = (vector['angle'] as num).toDouble();

      test('at $angle° — screen, fold state and screen light', () {
        expect(
          CoreMockupFold.activeScreen(angle).name,
          vector['activeScreen'],
        );
        expect(CoreMockupFold.innerIsFlat(angle), vector['isFlat']);
        expect(CoreMockupFold.foldState(angle).name, vector['foldState']);
        expect(
          1 - CoreMockupFold.innerScreenLight(angle),
          closeTo((vector['innerScreenDim'] as num).toDouble(), _kTolerance),
        );
        expect(
          1 - CoreMockupFold.coverScreenLight(angle),
          closeTo((vector['coverScreenDim'] as num).toDouble(), _kTolerance),
        );
      });
    }

    test(
      'closed backing fits the actual cover, including its rounded corners',
      () {
        final pose = poseAt(0);
        final body = (
          left: 4.0,
          top: 7.0,
          width: pose.width / 2 - 8,
          height: pose.height - 14,
        );
        const corners = (
          topLeft: 5.0,
          topRight: 12.0,
          bottomRight: 27.0,
          bottomLeft: 18.0,
        );
        final clip = pose.backingClip(
          coverBody: body,
          coverCorners: corners,
          coverUntil: 0,
        );
        final topLeft = CoreMockupFoldPose.project(
          pose.cover.matrix,
          body.left,
          body.top,
        );
        final tangent = CoreMockupFoldPose.project(
          pose.cover.matrix,
          body.left + corners.topLeft,
          body.top,
        );
        final bottomRight = CoreMockupFoldPose.project(
          pose.cover.matrix,
          body.left + body.width,
          body.top + body.height,
        );
        for (final p in clip) {
          expect(
            p.x,
            inInclusiveRange(
              topLeft.x - _kTolerance,
              bottomRight.x + _kTolerance,
            ),
          );
          expect(
            p.y,
            inInclusiveRange(
              topLeft.y - _kTolerance,
              bottomRight.y + _kTolerance,
            ),
          );
        }
        expect(
          clip.any(
            (p) =>
                (p.x - tangent.x).abs() < _kTolerance &&
                (p.y - tangent.y).abs() < _kTolerance,
          ),
          isTrue,
        );
        expect(
          clip.any(
            (p) =>
                (p.x - topLeft.x).abs() < _kTolerance &&
                (p.y - topLeft.y).abs() < _kTolerance,
          ),
          isFalse,
        );
        for (final angle in [1.0, 22.5, 44.0, 45.0, 90.0, 180.0]) {
          final outline = poseAt(
            angle,
          ).backingClip(coverBody: body, coverCorners: corners, coverUntil: 45);
          expect(outline.isNotEmpty, angle < 45, reason: '$angle°');
          expect(outline.every((p) => p.x.isFinite && p.y.isFinite), isTrue);
        }
      },
    );

    test(
      'Flip shows both inner leaves and turns continuously onto its cover',
      () {
        final model = MockupProfiles.galaxyZFlip7;
        final selected = MockupProfileSelection(
          model: model,
          condition: model.defaultCondition,
        );
        CoreMockupFoldPose flip(double angle) => CoreMockupFoldPose.compute(
          angle: angle,
          width: width,
          height: height,
          thickness: thickness,
          perspective: perspective,
          clamshell: true,
          coverUntil: model.coverUntil,
        );
        expect(selected.resolve(foldAngle: 18).display, MockupDisplay.cover);
        expect(selected.resolve(foldAngle: 18.01).display, MockupDisplay.inner);
        for (final angle in [36.0, 45.0, 90.0, 144.0]) {
          final pose = flip(angle);
          expect(pose.cover.visible, isFalse, reason: '$angle°');
          expect(pose.innerLeft.visible && pose.innerRight.visible, isTrue);
          if (angle >= 42) {
            expect(pose.yaw, closeTo(-pose.turn / 2, _kTolerance));
          }
        }
        // At cover activation the free edge of the lid projects over at
        // least four fifths of the base, including perspective and thickness.
        for (var degree = 0; degree < 45; degree++) {
          final a = flip(degree.toDouble());
          final b = flip(degree + 1.0);
          expect((b.yaw - a.yaw).abs(), lessThan(.075), reason: '$degree°');
        }
        final handoff = flip(model.coverUntil);
        double edgeX(List<double> matrix, double x) =>
            CoreMockupFoldPose.project(matrix, x, height / 2).x;
        final hinge = edgeX(handoff.innerRight.matrix, width / 2);
        final baseReach = edgeX(handoff.innerRight.matrix, width) - hinge;
        final lidReach = edgeX(handoff.cover.matrix, width / 2) - hinge;
        expect(lidReach / baseReach, greaterThan(.8));
        for (final angle in [0.0, 13.5, 18.0, 27.0, 36.0, 90.0, 179.9]) {
          final before = flip(angle);
          final after = flip(angle + .01);
          expect((before.yaw - after.yaw).abs(), lessThan(.002));
        }
        expect(flip(0).cover.visible, isTrue);
        expect(flip(0).yaw, 0);
        expect(flip(180).isFlat, isTrue);
      },
    );

    test(
      'display rotations preserve the physical chassis coordinates',
      () {
        const sample = (left: 4.0, top: 7.0, width: 5.0, height: 8.0);
        for (final model in [
          MockupProfiles.iphoneDuo,
          MockupProfiles.galaxyZFold7,
          MockupProfiles.galaxyZFlip7,
        ]) {
          final initial = model.defaultCondition.copyWith(
            display: MockupDisplay.cover,
          );
          const rotations = [
            MockupRotation.portrait,
            MockupRotation.landscapeLeft,
            MockupRotation.portraitUpsideDown,
            MockupRotation.landscapeRight,
          ];
          for (var i = 0; i < 4; i++) {
            final face = MockupProfileSelection(
              model: model,
              condition: initial.copyWith(rotation: rotations[i]),
            ).resolve(foldAngle: 0);
            final turns = (i + (model.horizontalHinge ? 1 : 0)) % 4;
            expect(face.foldPoseQuarterTurns, turns);
            final (w, h, box) = switch (turns) {
              0 => (60.0, 40.0, sample),
              1 => (
                40.0,
                60.0,
                (left: 25.0, top: 4.0, width: 8.0, height: 5.0),
              ),
              2 => (
                60.0,
                40.0,
                (left: 51.0, top: 25.0, width: 5.0, height: 8.0),
              ),
              _ => (
                40.0,
                60.0,
                (left: 7.0, top: 51.0, width: 8.0, height: 5.0),
              ),
            };
            expect(
              face.rectInFoldPose(box, w, h),
              sample,
              reason: '${model.id} ${rotations[i]}',
            );
          }
        }
      },
    );

    test(
      'Duo follows one continuous camera path across the display handoff',
      () {
        final model = MockupProfiles.iphoneDuo;
        CoreMockupFoldPose view(double angle, double scale) =>
            CoreMockupFoldPose.compute(
              width: 952 * scale,
              height: 670 * scale,
              thickness: 12 * scale,
              perspective: 2.5,
              angle: angle,
              book: true,
              displayCamera: model.displayCamera,
              coverUntil: model.coverUntil,
            );
        for (final scale in [1.0, .5]) {
          final half = 476 * scale;
          double x(CoreMockupFoldPart part, double u) =>
              CoreMockupFoldPose.project(part.matrix, u * half, 0).x;
          for (final angle in [0.0, 8.0]) {
            final pose = view(angle, scale);
            final width = x(pose.cover, 1) - x(pose.cover, 0);
            expect(width / half, inInclusiveRange(.94, 1.08));
            expect(pose.cover.visible, isTrue);
          }
          // Watch both screen edges and the hinge, including the exact
          // frame where the app switches faces. A camera cut would move
          // these points a sizable fraction of a slab in a single step.
          for (var degree = 1; degree <= 180; degree++) {
            final before = view(degree - 1.0, scale);
            final after = view(degree.toDouble(), scale);
            expect((after.yaw - before.yaw).abs(), lessThan(.05));
            for (final u in [0.0, 1.0, 2.0]) {
              final oldLeaf = u == 0 ? before.innerLeft : before.innerRight;
              final newLeaf = u == 0 ? after.innerLeft : after.innerRight;
              expect(
                (x(newLeaf, u) - x(oldLeaf, u)).abs(),
                lessThan(half * .07),
              );
            }
          }
          expect(view(45, scale).activeScreen, CoreMockupFoldScreen.cover);
          expect(view(45.01, scale).activeScreen, CoreMockupFoldScreen.inner);
          for (final angle in [66.0, 90.0, 135.0, 180.0]) {
            final pose = view(angle, scale);
            expect(pose.cover.visible, isFalse);
            final middle = x(pose.innerRight, 1);
            expect(x(pose.innerLeft, 1), closeTo(middle, 1e-8));
            expect(
              middle - x(pose.innerLeft, 0),
              closeTo(x(pose.innerRight, 2) - middle, 1e-8),
            );
            expect(pose.innerLeft.shade, lessThan(.15));
          }
        }
      },
    );

    test(
      'the book rear camera protrudes past its own rail at oblique angles',
      () {
        const corners = (
          topLeft: 12.0,
          topRight: 12.0,
          bottomLeft: 12.0,
          bottomRight: 12.0,
        );
        for (final angle in [90.0, 135.0]) {
          final pose = CoreMockupFoldPose.compute(
            angle: angle,
            width: 951,
            height: 669,
            thickness: 12,
            perspective: 2.5,
            book: true,
            coverUntil: 45,
          );
          final shell = pose
              .slabShells(
                innerCorners: corners,
                coverCorners: corners,
                roundedRail: true,
                rearCamera: true,
                sideButtons: true,
              )
              .first;
          double right(List<MockupShellPoint> points) =>
              points.map((p) => p.x).reduce((a, b) => a > b ? a : b);
          expect(
            right(shell.rearCamera),
            greaterThan(right(shell.outline)),
            reason: '$angle°',
          );
          expect(shell.buttons, hasLength(2));
          final bare = pose
              .slabShells(
                innerCorners: corners,
                coverCorners: corners,
                roundedRail: true,
              )
              .first;
          expect(bare.rearCamera, isEmpty);
          expect(bare.outline, shell.outline);
        }
      },
    );

    test('the folded Duo mask includes the rail beneath both key mounts', () {
      final model = MockupProfiles.iphoneDuo;
      final selection = MockupProfileSelection(
        model: model,
        condition: model.defaultCondition,
      );
      final inner = selection.resolve(foldAngle: 180);
      final cover = selection.resolve(foldAngle: 0);
      for (final scale in [.3, 1.0]) {
        final width = inner.bodyWidth * scale;
        final height = inner.bodyHeight * scale;
        final fitted = cover.fitFrame(width / 2, height);
        MockupCorners radii(MockupViewport view, double scale) {
          final c = view.cornersInFoldPose;
          double outer(double radius) => (radius + view.frameRail) * scale;
          return (
            topLeft: outer(c.topLeft),
            topRight: outer(c.topRight),
            bottomLeft: outer(c.bottomLeft),
            bottomRight: outer(c.bottomRight),
          );
        }

        final fixed = radii(inner, scale);
        final lid = radii(cover, fitted.scale);
        for (final angle in [0.0, 1.0, 2.0, 3.0, 5.0, 7.0, 9.0]) {
          final pose = CoreMockupFoldPose.compute(
            width: width,
            height: height,
            angle: angle,
            thickness: 12 * scale,
            perspective: 2.5,
            displayCamera: model.displayCamera,
            coverUntil: model.coverUntil,
          );
          final clip = pose.backingClip(
            coverBody: fitted.body,
            coverCorners: lid,
            fixedRailCorners: fixed,
            coverUntil: model.coverUntil,
            roundedRail: true,
          );
          final rail = pose
              .slabShells(
                innerCorners: fixed,
                coverCorners: lid,
                roundedRail: true,
              )
              .first
              .outline;
          for (final key in pose.sideButtonOutlines(innerViewport: inner)) {
            final ys = key.map((p) => p.y).toList()..sort();
            final y = (ys.first + ys.last) / 2;
            List<double> crossings(List<MockupShellPoint> polygon) {
              final xs = <double>[];
              var a = polygon.last;
              for (final b in polygon) {
                if ((a.y > y) != (b.y > y)) {
                  xs.add(a.x + (y - a.y) * (b.x - a.x) / (b.y - a.y));
                }
                a = b;
              }
              return xs..sort();
            }

            final edge = crossings(rail).last;
            expect(
              edge,
              greaterThan(crossings(key).first),
              reason: '$angle° key mount',
            );
            if (clip.isNotEmpty) {
              expect(
                crossings(clip).last,
                greaterThanOrEqualTo(edge - 1e-6),
                reason: '$angle° visible rail at scale $scale',
              );
            }
          }
        }
      }
    });

    test(
      'a partly closed Flip has a rounded hinge end around the fitted lid',
      () {
        const body = (left: 8.0, top: 3.0, width: 170.0, height: 154.0);
        const corners = (
          topLeft: 12.0,
          topRight: 25.0,
          bottomRight: 25.0,
          bottomLeft: 12.0,
        );
        final pose = CoreMockupFoldPose.compute(
          angle: 14,
          width: 380,
          height: 160,
          thickness: 6,
          perspective: 2.5,
          clamshell: true,
          coverUntil: 18,
        );
        final clip = pose.backingClip(
          coverBody: body,
          coverCorners: corners,
          coverUntil: 18,
          clamshell: true,
          roundedRail: true,
        );
        expect(clip, isNotEmpty);
        final corner = CoreMockupFoldPose.project(
          pose.cover.matrix,
          body.left,
          body.top,
        );
        // A bounding rectangle would contain the empty corner beyond the glass.
        var inside = false;
        for (var i = 0; i < clip.length; i++) {
          final a = clip[i];
          final b = clip[(i + 1) % clip.length];
          if ((a.y > corner.y) != (b.y > corner.y) &&
              corner.x < a.x + (corner.y - a.y) * (b.x - a.x) / (b.y - a.y)) {
            inside = !inside;
          }
        }
        expect(inside, isFalse);
      },
    );

    test('the Flip cover mask clears the free corners of the exposed base', () {
      const corners = (
        topLeft: 18.0,
        topRight: 18.0,
        bottomLeft: 18.0,
        bottomRight: 18.0,
      );
      const cover = (left: 6.0, top: 2.0, width: 175.0, height: 156.0);
      for (final angle in [19.0, 22.0, 24.0, 26.0]) {
        final pose = CoreMockupFoldPose.compute(
          angle: angle,
          width: 380,
          height: 160,
          thickness: 6,
          perspective: 2.5,
          clamshell: true,
          coverUntil: 18,
        );
        final mask = pose.backingClip(
          coverBody: cover,
          coverCorners: corners,
          coverUntil: 18,
          roundedRail: true,
          clamshell: true,
        );
        final base = pose
            .slabShells(
              innerCorners: corners,
              coverCorners: corners,
              roundedRail: true,
              coverBody: cover,
            )
            .first;
        final tangent = CoreMockupFoldPose.project(
          pose.innerRight.matrix,
          380 - 18,
          80,
        );
        // The free edge is on the right before rotating the stage to portrait.
        final edge = base.outline.where((p) => p.x > tangent.x).toList();
        expect(edge, isNotEmpty);
        for (final p in edge) {
          for (var i = 0; i < mask.length; i++) {
            final a = mask[i];
            final b = mask[(i + 1) % mask.length];
            final cross = (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x);
            expect(
              cross,
              greaterThanOrEqualTo(-.00001),
              reason: '$angle° at $p',
            );
          }
        }
      }
    });

    test(
      'Flip cover optics follow the projected lens height in every rotation',
      () {
        final model = MockupProfiles.galaxyZFlip7;
        for (final rotation in MockupRotation.values) {
          final profile = MockupProfileSelection(
            model: model,
            condition: model.defaultCondition.copyWith(rotation: rotation),
          );
          final cover = profile.resolve(foldAngle: 0);
          final inner = profile.resolve(foldAngle: 180);
          for (final angle in [0.0, 14.0, 22.0, 35.0, 90.0]) {
            final pose = CoreMockupFoldPose.compute(
              angle: angle,
              width: 780,
              height: 360,
              thickness: 12,
              perspective: 2.5,
              clamshell: true,
            );
            final mesh = pose.optics(
              innerViewport: inner,
              coverViewport: cover,
              coverWidth: 390,
              showCamera: true,
            );
            final glassOnly = pose.optics(
              innerViewport: inner,
              coverViewport: cover,
              coverWidth: 390,
              showCamera: false,
            );
            final caps = mesh.cover
                .where((face) => face.rgb == 0x080d14)
                .toList();
            expect(glassOnly.cover.every((f) => f.rgb == 0x42545b), isTrue);
            expect(
              mesh.rightGlass.map((f) => f.points),
              glassOnly.rightGlass.map((f) => f.points),
            );
            if (!pose.cover.visible) {
              expect(caps, isEmpty);
              continue;
            }
            expect(caps, hasLength(2));
            final w = cover.hasHorizontalHinge ? 360.0 : 390.0;
            final h = cover.hasHorizontalHinge ? 390.0 : 360.0;
            final fit = cover.fitFrame(w, h);
            for (final lens in cover.cameraBounds) {
              final bounds = cover.rectInFoldPose(
                (
                  left: fit.screen.left + lens.left * fit.scale,
                  top: fit.screen.top + lens.top * fit.scale,
                  width: lens.width * fit.scale,
                  height: lens.height * fit.scale,
                ),
                w,
                h,
              );
              final x = bounds.left + bounds.width * .72;
              final y = bounds.top + bounds.height / 2;
              const z = 12 * (.10 + .63 * .89);
              final m = pose.cover.matrix;
              final divisor = m[3] * x + m[7] * y + m[11] * z + m[15];
              final px = (m[0] * x + m[4] * y + m[8] * z + m[12]) / divisor;
              final py = (m[1] * x + m[5] * y + m[9] * z + m[13]) / divisor;
              expect(
                caps.any(
                  (cap) =>
                      (cap.points.first.x - px).abs() < .00001 &&
                      (cap.points.first.y - py).abs() < .00001,
                ),
                isTrue,
                reason: '$rotation $angle°',
              );
              final flat = CoreMockupFoldPose.project(m, x, y);
              expect(
                (px - flat.x).abs() + (py - flat.y).abs(),
                greaterThan(.0001),
              );
            }
          }
        }
      },
    );

    test('lid walls meet the fitted rear frame at an intermediate angle', () {
      final pose = poseAt(24);
      final body = (
        left: 4.0,
        top: 7.0,
        width: width / 2 - 13,
        height: height - 16,
      );
      const square = (
        topLeft: 0.0,
        topRight: 0.0,
        bottomLeft: 0.0,
        bottomRight: 0.0,
      );
      final shell = pose
          .slabShells(
            coverBody: body,
            innerCorners: square,
            coverCorners: square,
          )
          .last;
      final painted = [
        ...shell.outline,
        for (final wall in shell.walls) ...wall.points,
      ];
      var attachedCorners = 0;
      for (final x in [body.left, body.left + body.width]) {
        for (final y in [body.top, body.top + body.height]) {
          final corner = CoreMockupFoldPose.project(pose.cover.matrix, x, y);
          if (painted.any(
            (p) =>
                (p.x - corner.x).abs() < _kTolerance &&
                (p.y - corner.y).abs() < _kTolerance,
          )) {
            attachedCorners++;
          }
        }
      }
      expect(attachedCorners, greaterThanOrEqualTo(2));
    });

    test('an angle outside the range reads as the nearer end', () {
      expect(CoreMockupFold.clampAngle(-40), CoreMockupFold.closed);
      expect(CoreMockupFold.clampAngle(400), CoreMockupFold.flat);
      expect(poseAt(-40), poseAt(CoreMockupFold.closed));
      expect(poseAt(400), poseAt(CoreMockupFold.flat));
    });

    test('a screen is never lit while the other carries the content', () {
      for (var angle = 0.0; angle <= 180; angle += 1) {
        final onCover =
            CoreMockupFold.activeScreen(angle) == CoreMockupFoldScreen.cover;
        // The content moves at the angle where both screens are dark.
        if (onCover) {
          expect(CoreMockupFold.innerScreenLight(angle), 0, reason: '$angle°');
        } else {
          expect(CoreMockupFold.coverScreenLight(angle), 0, reason: '$angle°');
        }
      }
    });
  });

  group('CoreMockupFoldPose — where each part is drawn', () {
    for (final vector in vectors) {
      final angle = (vector['angle'] as num).toDouble();
      final parts = vector['parts'] as Map<String, dynamic>;

      test('at $angle° — every part lands where the table says', () {
        final pose = poseAt(angle);
        final failures = <String>[];

        for (final entry in parts.entries) {
          final expected = entry.value as Map<String, dynamic>;
          final part = _part(pose, entry.key);
          final box = boxOf(entry.key);
          if (part.visible != expected['visible']) {
            failures.add(
              '${entry.key}: visible ${part.visible}, '
              'table ${expected['visible']}',
            );
          }
          final corners = [
            CoreMockupFoldPose.project(part.matrix, 0, 0),
            CoreMockupFoldPose.project(part.matrix, box.width, 0),
            CoreMockupFoldPose.project(part.matrix, 0, box.height),
            CoreMockupFoldPose.project(part.matrix, box.width, box.height),
          ];
          final table = (expected['corners'] as List<dynamic>)
              .cast<List<dynamic>>();
          for (var i = 0; i < corners.length; i++) {
            final x = (table[i][0] as num).toDouble();
            final y = (table[i][1] as num).toDouble();
            if ((corners[i].x - x).abs() > _kTolerance ||
                (corners[i].y - y).abs() > _kTolerance) {
              failures.add(
                '${entry.key} corner $i: (${corners[i].x}, ${corners[i].y}), '
                'table ($x, $y)',
              );
            }
          }
        }

        expect(failures, isEmpty, reason: failures.join('\n'));
      });
    }

    test('open flat, both halves lie where the open body lies', () {
      final pose = poseAt(CoreMockupFold.flat);
      for (final part in [pose.innerLeft, pose.innerRight]) {
        final origin = CoreMockupFoldPose.project(part.matrix, 0, 0);
        final far = CoreMockupFoldPose.project(part.matrix, width, height);
        expect(origin.x, closeTo(0, _kTolerance));
        expect(origin.y, closeTo(0, _kTolerance));
        expect(far.x, closeTo(width, _kTolerance));
        expect(far.y, closeTo(height, _kTolerance));
        expect(part.visible, isTrue);
        expect(part.shade, closeTo(0, _kTolerance));
      }
      expect(pose.isFlat, isTrue);
      expect(pose.cover.visible, isFalse);
    });

    test('shut, the cover stands in the middle of the stage, facing out', () {
      final pose = poseAt(CoreMockupFold.closed);
      final left = CoreMockupFoldPose.project(pose.cover.matrix, 0, 0).x;
      final right = CoreMockupFoldPose.project(
        pose.cover.matrix,
        width / 2,
        0,
      ).x;

      expect(pose.cover.visible, isTrue);
      expect(pose.innerLeft.visible, isFalse);
      // Reads left to right: the hinge end is on the left.
      expect(left, lessThan(right));
      expect((left + right) / 2, closeTo(width / 2, _kTolerance));
      expect(pose.cover.shade, closeTo(0, _kTolerance));
    });

    test('what is drawn stays centred on the stage at every angle', () {
      for (var angle = 0.0; angle <= 180; angle += 3) {
        final pose = poseAt(angle);
        final reach = [
          CoreMockupFoldPose.project(pose.innerRight.matrix, width / 2, 0).x,
          CoreMockupFoldPose.project(pose.innerRight.matrix, width, 0).x,
          CoreMockupFoldPose.project(pose.edgeRight.matrix, thickness, 0).x,
          CoreMockupFoldPose.project(pose.innerLeft.matrix, 0, 0).x,
          CoreMockupFoldPose.project(pose.edgeLeft.matrix, 0, 0).x,
          CoreMockupFoldPose.project(pose.cover.matrix, 0, 0).x,
          CoreMockupFoldPose.project(pose.cover.matrix, width / 2, 0).x,
        ]..sort();

        expect(
          (reach.first + reach.last) / 2,
          closeTo(width / 2, _kTolerance),
          reason: '$angle°',
        );
      }
    });

    test('a part-open device is narrower than an open one', () {
      final pose = poseAt(CoreMockupFold.halfOpen);
      final left = CoreMockupFoldPose.project(pose.innerLeft.matrix, 0, 0).x;
      final right = CoreMockupFoldPose.project(
        pose.innerRight.matrix,
        width,
        0,
      ).x;

      expect(right - left, lessThan(width));
      expect(pose.innerLeft.visible, isTrue);
      expect(pose.innerRight.visible, isTrue);
      // Both halves are turned, so both carry some shade.
      expect(pose.innerLeft.shade, greaterThan(0));
      expect(pose.innerRight.shade, greaterThan(0));
    });

    test('the inner face of the left half and the cover never show '
        'together', () {
      for (var angle = 0.0; angle <= 180; angle += 1) {
        final pose = poseAt(angle);
        expect(
          pose.innerLeft.visible && pose.cover.visible,
          isFalse,
          reason: '$angle°',
        );
      }
    });

    test('an edge ends where the corner of the face behind it cuts it', () {
      CoreMockupFoldCorner corner(String key) {
        final pair = (geometry[key] as List<dynamic>).cast<num>();

        return (x: pair[0].toDouble(), y: pair[1].toDouble());
      }

      final inner = corner('innerCorner');
      final cover = corner('coverCorner');
      var compared = 0;

      for (final vector in vectors) {
        final angle = (vector['angle'] as num).toDouble();
        final pose = poseAt(angle);
        final cuts = vector['edgeCuts'] as Map<String, dynamic>;
        final actual = {
          'right': pose.rightEdgeCut(top: inner, bottom: inner),
          'left': pose.leftEdgeCut(
            innerTop: inner,
            innerBottom: inner,
            coverTop: cover,
            coverBottom: cover,
          ),
        };

        for (final side in actual.keys) {
          final expected = cuts[side] as Map<String, dynamic>?;
          // The table states a cut only where the edge is drawn.
          if (expected == null) continue;
          final cut = actual[side]!;
          expect(
            cut.outlineAtEnd,
            expected['outlineAtEnd'],
            reason: '$angle° $side',
          );
          for (final (end, got) in [('top', cut.top), ('bottom', cut.bottom)]) {
            final want = (expected[end] as List<dynamic>).cast<num>();
            expect(
              got.x,
              closeTo(want[0].toDouble(), _kTolerance * want[0].abs() + 1e-5),
              reason: '$angle° $side $end across',
            );
            expect(got.y, want[1].toDouble(), reason: '$angle° $side $end');
            compared++;
          }
        }
      }

      // A table with no cut in it would pass by comparing nothing.
      expect(compared, greaterThan(20));
    });

    test('the left edge is cut by the face its slab does not show', () {
      const inner = (x: 16.0, y: 16.0);
      const cover = (x: 24.0, y: 20.0);
      CoreMockupFoldEdgeCut cutAt(double angle) => poseAt(angle).leftEdgeCut(
        innerTop: inner,
        innerBottom: inner,
        coverTop: cover,
        coverBottom: cover,
      );

      // Nearly shut the cover faces out, so the outline is the inner face's.
      expect(poseAt(20).cover.visible, isTrue);
      expect(cutAt(20).outlineAtEnd, isTrue);
      expect(cutAt(20).top.y, inner.y);
      // Held open the inner face shows, so the outline is the cover's.
      expect(poseAt(120).cover.visible, isFalse);
      expect(cutAt(120).outlineAtEnd, isFalse);
      expect(cutAt(120).top.y, cover.y);
    });

    test('a square corner cuts nothing, and the cut scales with the '
        'device', () {
      const square = (x: 0.0, y: 0.0);
      const round = (x: 16.0, y: 16.0);
      final pose = poseAt(CoreMockupFold.halfOpen);

      expect(pose.rightEdgeCut(top: square, bottom: round).top, square);
      expect(
        pose.rightEdgeCut(top: square, bottom: round).bottom.x,
        isPositive,
      );
      // Each end is cut by its own corner, on both faces of the left slab.
      for (final angle in [20.0, CoreMockupFold.halfOpen]) {
        final left = poseAt(angle).leftEdgeCut(
          innerTop: square,
          innerBottom: round,
          coverTop: square,
          coverBottom: round,
        );
        expect(left.top, square, reason: '$angle°');
        expect(left.bottom.x, isPositive, reason: '$angle°');
      }

      const scale = 1.5;
      final scaled = CoreMockupFoldPose.compute(
        angle: CoreMockupFold.halfOpen,
        width: width * scale,
        height: height * scale,
        thickness: thickness * scale,
        perspective: perspective,
      );
      final base = pose.rightEdgeCut(top: round, bottom: round).top;
      final grown = scaled
          .rightEdgeCut(
            top: (x: round.x * scale, y: round.y * scale),
            bottom: (x: round.x * scale, y: round.y * scale),
          )
          .top;

      expect(grown.x, closeTo(base.x * scale, _kTolerance * base.x));
      expect(grown.y, round.y * scale);
    });

    test('the pose scales with the device', () {
      const scale = 1.5;
      final base = poseAt(CoreMockupFold.halfOpen);
      final scaled = CoreMockupFoldPose.compute(
        angle: CoreMockupFold.halfOpen,
        width: width * scale,
        height: height * scale,
        thickness: thickness * scale,
        perspective: perspective,
      );
      final a = CoreMockupFoldPose.project(base.innerLeft.matrix, 0, 0);
      final b = CoreMockupFoldPose.project(scaled.innerLeft.matrix, 0, 0);

      expect(b.x, closeTo(a.x * scale, _kTolerance));
      expect(b.y, closeTo(a.y * scale, _kTolerance));
    });
  });
}
