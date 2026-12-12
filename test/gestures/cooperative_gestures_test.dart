import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map/src/gestures/scroll_zoom.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

typedef MapFixture = ({
  MapController map,
  ScrollController scroll,
  Offset center,
});

Future<MapFixture> mountMap(
  WidgetTester tester, {
  InteractionOptions options = const InteractionOptions(
    cooperativeGestures: true,
  ),
}) async {
  final map = MapController();
  final scroll = ScrollController();
  addTearDown(map.dispose);
  addTearDown(scroll.dispose);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ListView(
        controller: scroll,
        children: [
          SizedBox(
            height: 400,
            child: FlutterMap(
              mapController: map,
              options: MapOptions(
                initialCenter: const LatLng(0, 0),
                initialZoom: 5,
                interactionOptions: options,
              ),
              children: const [],
            ),
          ),
          const SizedBox(height: 800),
        ],
      ),
    ),
  );
  return (
    map: map,
    scroll: scroll,
    center: tester.getCenter(find.byType(FlutterMap)),
  );
}

void expectCamera(MapController map, MapCamera camera) {
  expect(map.camera.center, camera.center);
  expect(map.camera.zoom, camera.zoom);
  expect(map.camera.rotation, camera.rotation);
}

void main() {
  for (final distance in [20.0, 90.0]) {
    testWidgets('single touch ${distance.toInt()}px flick scrolls page only', (
      tester,
    ) async {
      final fixture = await mountMap(tester);
      final camera = fixture.map.camera;
      final gesture = await tester.startGesture(fixture.center);
      for (var i = 1; i <= 5; i++) {
        await gesture.moveBy(
          Offset(0, i == 1 ? -distance : -20),
          timeStamp: Duration(milliseconds: i * 10),
        );
      }
      await gesture.up(timeStamp: const Duration(milliseconds: 51));
      await tester.pumpAndSettle();

      expect(fixture.scroll.offset, greaterThan(0));
      expectCamera(fixture.map, camera);
    });
  }

  testWidgets('lifting one finger during a pan stops map movement', (
    tester,
  ) async {
    final fixture = await mountMap(tester);
    final camera = fixture.map.camera;
    final first = await tester.startGesture(fixture.center.translate(-40, 0));
    final second = await tester.startGesture(fixture.center.translate(40, 0));
    for (var i = 1; i <= 5; i++) {
      final time = Duration(milliseconds: i * 10);
      await first.moveBy(const Offset(0, -15), timeStamp: time);
      await second.moveBy(const Offset(0, -15), timeStamp: time);
      await tester.pump(const Duration(milliseconds: 10));
    }

    expect(fixture.map.camera.center, isNot(camera.center));
    expect(fixture.map.camera.zoom, camera.zoom);
    expect(fixture.scroll.offset, 0);

    final afterLift = fixture.map.camera;
    await second.up(timeStamp: const Duration(milliseconds: 51));
    await tester.pumpAndSettle();
    expectCamera(fixture.map, afterLift);
    await first.moveBy(const Offset(0, -20));
    await first.moveBy(const Offset(0, -40));
    await first.up();
    await tester.pumpAndSettle();

    expectCamera(fixture.map, afterLift);
    expect(fixture.scroll.offset, 0);
  });

  for (final pinch in [false, true]) {
    testWidgets('rejoining keeps the ${pinch ? 'pinch' : 'pan'} focal point', (
      tester,
    ) async {
      final fixture = await mountMap(tester);
      final left = fixture.center.translate(-50, 0);
      final right = fixture.center.translate(50, 0);
      final first = await tester.startGesture(left);
      final second = await tester.startGesture(right);
      await first.moveBy(const Offset(0, -40));
      await second.moveBy(const Offset(0, -40));
      await second.up();
      final before = fixture.map.camera;
      await first.moveTo(left);
      expectCamera(fixture.map, before);

      final third = await tester.startGesture(right);
      const pan = Offset(0, -30);
      await first.moveBy(pinch ? const Offset(-30, 0) : pan);
      await third.moveBy(pinch ? const Offset(30, 0) : pan);
      await first.up();
      await third.up();
      await tester.pumpAndSettle();

      final after = fixture.map.camera;
      final shift =
          after.projectAtZoom(after.center) -
          after.projectAtZoom(before.center);
      expect(shift.dx, closeTo(0, 1e-6));
      expect(shift.dy, closeTo(pinch ? 0 : -pan.dy, 1e-6));
      expect(
        after.zoom,
        pinch ? greaterThan(before.zoom) : equals(before.zoom),
      );
      expect(after.rotation, before.rotation);
      expect(fixture.scroll.offset, 0);
    });
  }

  testWidgets('two fingers pinch zoom without scrolling page', (tester) async {
    final fixture = await mountMap(tester);
    final zoom = fixture.map.camera.zoom;
    final first = await tester.startGesture(fixture.center.translate(-30, 0));
    final second = await tester.startGesture(fixture.center.translate(30, 0));
    await first.moveBy(const Offset(-40, 0));
    await second.moveBy(const Offset(40, 0));
    await tester.pump();

    expect(fixture.map.camera.zoom, greaterThan(zoom));
    expect(fixture.scroll.offset, 0);
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
  });

  testWidgets('second finger does not reclaim an active page drag', (
    tester,
  ) async {
    final fixture = await mountMap(tester);
    final camera = fixture.map.camera;
    final first = await tester.startGesture(fixture.center);
    await first.moveBy(const Offset(0, -30));
    await first.moveBy(const Offset(0, -40));
    await tester.pump();
    expect(fixture.scroll.offset, greaterThan(0));

    final second = await tester.startGesture(fixture.center.translate(60, 0));
    await second.moveBy(const Offset(0, -60));
    await first.moveBy(const Offset(0, -40));
    await second.up();
    await first.up();
    await tester.pumpAndSettle();
    expectCamera(fixture.map, camera);
  });

  testWidgets('double-tap drag wins from its first 20px movement', (
    tester,
  ) async {
    final fixture = await mountMap(tester);
    final camera = fixture.map.camera;
    await tester.tapAt(fixture.center);
    await tester.pump(const Duration(milliseconds: 100));
    final second = await tester.startGesture(fixture.center);
    await second.moveBy(const Offset(0, -20));
    await tester.pump();

    expect(fixture.map.camera.zoom, isNot(camera.zoom));
    expect(fixture.map.camera.center, camera.center);
    expect(fixture.scroll.offset, 0);
    await second.up();
    await tester.pumpAndSettle();
  });

  testWidgets('Web Control-wheel keeps the same zoom rate and focal point', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    final fixture = await mountMap(
      tester,
      options: const InteractionOptions(
        cooperativeGestures: true,
        scrollZoomOptions: ScrollZoomOptions.snap(),
      ),
    );
    final camera = fixture.map.camera;
    final position = fixture.center.translate(80, 40);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendEventToBinding(
      PointerScaleEvent(position: position, scale: math.exp(-0.5)),
    );
    // A Web scale signal encodes 100 physical pixels. Flutter delivers the
    // opposite scroll signal in logical pixels, 50 on this display.
    expect(fixture.map.camera.zoom, camera.zoom - 0.25);
    await tester.sendEventToBinding(
      PointerScrollEvent(position: position, scrollDelta: const Offset(0, -50)),
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(fixture.map.camera.zoom, camera.zoom);
    expect(
      fixture.map.camera.center.latitude,
      closeTo(camera.center.latitude, 1e-9),
    );
    expect(
      fixture.map.camera.center.longitude,
      closeTo(camera.center.longitude, 1e-9),
    );
    expect(fixture.scroll.offset, 0);
  });

  testWidgets('Web scale preserves immediate smooth wheel ticks', (
    tester,
  ) async {
    final now = ScrollZoomHandler.currentTimestamp;
    ScrollZoomHandler.currentTimestamp = tester.binding.clock.now;
    addTearDown(() => ScrollZoomHandler.currentTimestamp = now);
    final fixture = await mountMap(tester);
    final zoom = fixture.map.camera.zoom;
    const wheelTick = 4.000244140625;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendEventToBinding(
      PointerScaleEvent(
        position: fixture.center,
        scale: math.exp(-wheelTick * tester.view.devicePixelRatio / 200),
      ),
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump(const Duration(milliseconds: 16));
    final firstFrame = fixture.map.camera.zoom;
    await tester.pumpAndSettle();
    expect(firstFrame, lessThan(zoom));
    expect(fixture.scroll.offset, 0);
  });

  testWidgets('mouse drag still pans the map', (tester) async {
    final fixture = await mountMap(tester);
    final center = fixture.map.camera.center;
    await tester.dragFrom(
      fixture.center,
      const Offset(0, -80),
      kind: PointerDeviceKind.mouse,
    );
    expect(fixture.map.camera.center, isNot(center));
    expect(fixture.scroll.offset, 0);
  });

  for (final key in [
    null,
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.metaLeft,
  ]) {
    testWidgets('scroll wheel with ${key?.keyLabel ?? 'no modifier'}', (
      tester,
    ) async {
      final fixture = await mountMap(
        tester,
        options: const InteractionOptions(
          cooperativeGestures: true,
          scrollZoomOptions: ScrollZoomOptions.snap(),
        ),
      );
      final camera = fixture.map.camera;
      if (key != null) await tester.sendKeyDownEvent(key);
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: fixture.center,
          scrollDelta: const Offset(0, 100),
        ),
      );
      if (key != null) await tester.sendKeyUpEvent(key);
      await tester.pumpAndSettle();
      if (key == null) {
        expect(fixture.scroll.offset, 100);
        expectCamera(fixture.map, camera);
      } else {
        expect(fixture.scroll.offset, 0);
        expect(fixture.map.camera.zoom, lessThan(camera.zoom));
        expect(fixture.map.camera.rotation, camera.rotation);
      }
    });
  }
}
