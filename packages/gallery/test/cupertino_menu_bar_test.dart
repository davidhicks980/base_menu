import 'package:base_menu/base_menu.dart';
import 'package:base_menu_gallery/looking_glass/looking_glass_app.dart';
import 'package:base_menu_gallery/sequoia/sequoia_app.dart';
import 'package:base_menu_gallery/shared/browser_context_menu_blocker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, demo, height) in <(String, Widget, double)>[
    ('Sequoia', const SequoiaApp(), 800.0),
    ('Looking Glass', const LookingGlassApp(), 800.0),
    ('Looking Glass in a short window', const LookingGlassApp(), 300.0),
  ]) {
    testWidgets('$name switches menus with the pointer at the bottom of the anchor', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(1200.0, height));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(home: ContextMenuBlocker(child: demo)));

      final selectionAnchor = find.ancestor(
        of: find.text('Selection'),
        matching: find.byType(BaseMenuItem),
      );
      final viewLabel = find.text('View');
      final selectionCenter = tester.getCenter(selectionAnchor);
      final selectionBottom = tester.getRect(selectionAnchor).bottomCenter;
      final selectionEdge = selectionBottom - const Offset(0.0, 1.0);
      final TestGesture mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: selectionCenter);
      await mouse.down(selectionCenter);
      await mouse.up();
      await tester.pump();
      await mouse.moveTo(selectionEdge);
      await tester.pump();
      expect(find.text('Select All'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump();
      // Let the mouse tracker update after the overlay changes and run any hover timer.
      await tester.pump(MenuAimInterceptor.defaultAimTimeout);

      expect(find.text('Select All'), findsNothing);
      expect(find.text('Command Palette...'), findsOneWidget);
      expect(BaseMenuItem.isFocusedOf(tester.element(viewLabel)), isTrue);

      await mouse.moveTo(tester.getCenter(viewLabel));
      await tester.pump();
      await mouse.moveTo(selectionCenter);
      await tester.pump();
      await tester.pump(MenuAimInterceptor.defaultAimTimeout);

      expect(find.text('Select All'), findsOneWidget);
      expect(find.text('Command Palette...'), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
