import 'package:barcode_display/barcode_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const List<bool> bars = <bool>[true, false, true, true, false, true];

Future<void> pumpBarcode(WidgetTester tester, Widget child) {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(home: Scaffold(body: Align(alignment: Alignment.topLeft, child: child))),
  );
}

Finder get painted => find.descendant(of: find.byType(AppBarcode), matching: find.byType(CustomPaint));

void main() {
  testWidgets('se anuncia como imagen con su etiqueta', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpBarcode(tester, const AppBarcode(modules: bars, semanticLabel: 'Código de barras, 2 0348'));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Código de barras, 2 0348')),
      matchesSemantics(label: 'Código de barras, 2 0348', isImage: true),
    );
    semantics.dispose();
  });

  testWidgets('mide lo que se le pide o el ancho disponible', (WidgetTester tester) async {
    await pumpBarcode(tester, const AppBarcode(modules: bars, semanticLabel: 'c', width: 232, height: 93));
    expect(tester.getSize(find.byType(AppBarcode)), const Size(232, 93));

    await pumpBarcode(tester, const SizedBox(width: 250, child: AppBarcode(modules: bars, semanticLabel: 'c')));
    expect(tester.getSize(find.byType(AppBarcode)), const Size(250, 250 / BarcodeDefaults.aspectRatio));
  });

  testWidgets('pinta el fondo y las barras con sus colores y zonas en blanco', (WidgetTester tester) async {
    await pumpBarcode(
      tester,
      const AppBarcode(
        modules: bars,
        semanticLabel: 'c',
        width: 100,
        height: 40,
        leadingQuietZone: 3,
        trailingQuietZone: 1,
        color: Color(0xFF112233),
        backgroundColor: Color(0xFFFFEEDD),
      ),
    );

    // 3 + 6 + 1 = 10 módulos de 10 px: las barras empiezan en x = 30.
    expect(
      painted,
      paints
        ..rect(rect: const Rect.fromLTWH(0, 0, 100, 40), color: const Color(0xFFFFEEDD))
        ..path(
          color: const Color(0xFF112233),
          includes: <Offset>[const Offset(31, 1), const Offset(39, 39), const Offset(60, 20), const Offset(89, 20)],
          excludes: <Offset>[const Offset(29, 20), const Offset(45, 20), const Offset(75, 20), const Offset(91, 20)],
        ),
    );
  });

  testWidgets('las barras largas bajan más que las demás', (WidgetTester tester) async {
    await pumpBarcode(
      tester,
      const AppBarcode(
        modules: bars,
        semanticLabel: 'c',
        width: 60,
        height: 100,
        leadingQuietZone: 0,
        trailingQuietZone: 0,
        tallModules: <int>{0, 1, 2},
      ),
    );

    expect(
      painted,
      paints
        ..rect()
        ..path(
          includes: <Offset>[const Offset(5, 99), const Offset(25, 99), const Offset(35, 90), const Offset(55, 90)],
          excludes: <Offset>[const Offset(15, 50), const Offset(35, 99), const Offset(55, 99)],
        ),
    );
  });

  test('cada módulo mide píxeles enteros de la pantalla', () {
    final List<bool> modules = List<bool>.filled(95, true);
    BarcodePainter painter(double ratio) =>
        BarcodePainter(modules: modules, trailingQuietZone: 7, devicePixelRatio: ratio);

    expect(painter(1).moduleWidthFor(232), 2);
    expect(painter(3).moduleWidthFor(232), 2);
    expect(painter(3).moduleWidthFor(300), closeTo(7 / 3, 1e-9));
    // Sin sitio para un píxel por módulo, no desaparece.
    expect(painter(1).moduleWidthFor(56.5), 0.5);
  });

  test('BarcodePainter repinta solo cuando cambia algo de lo que dibuja', () {
    const BarcodePainter painter = BarcodePainter(modules: bars);

    expect(painter.shouldRepaint(BarcodePainter(modules: List<bool>.of(bars))), isFalse);
    for (final BarcodePainter changed in <BarcodePainter>[
      const BarcodePainter(modules: <bool>[true]),
      const BarcodePainter(modules: bars, tallModules: <int>{0}),
      const BarcodePainter(modules: bars, leadingQuietZone: 1),
      const BarcodePainter(modules: bars, trailingQuietZone: 1),
      const BarcodePainter(modules: bars, color: Color(0xFF111111)),
      const BarcodePainter(modules: bars, backgroundColor: Color(0xFF111111)),
      const BarcodePainter(modules: bars, devicePixelRatio: 2),
    ]) {
      expect(painter.shouldRepaint(changed), isTrue);
    }
  });
}
