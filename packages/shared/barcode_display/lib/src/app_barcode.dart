import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'barcode_defaults.dart';

/// Dibuja un código de barras lineal a partir de [modules]: `true` es barra y
/// `false`, espacio, de izquierda a derecha.
///
/// No sabe de formatos: los módulos los calcula otro (p. ej. el paquete
/// `ean13`), así que sirve para cualquier código lineal. Por defecto es negro
/// sobre blanco también en el tema oscuro: muchos lectores no leen un código
/// invertido.
///
/// Ocupa el ancho disponible (o [width]) y ajusta cada módulo a píxeles
/// enteros de la pantalla, para que todas las barras midan lo que les toca. Lo
/// que sobra queda en blanco a los lados.
class AppBarcode extends StatelessWidget {
  const AppBarcode({
    super.key,
    required this.modules,
    required this.semanticLabel,
    this.width,
    this.height,
    this.tallModules = const <int>{},
    this.leadingQuietZone = BarcodeDefaults.quietZone,
    this.trailingQuietZone = BarcodeDefaults.quietZone,
    this.color = BarcodeDefaults.color,
    this.backgroundColor = BarcodeDefaults.backgroundColor,
  })  : assert(leadingQuietZone >= 0),
        assert(trailingQuietZone >= 0);

  final List<bool> modules;

  /// Lo que anuncia el lector de pantalla (p. ej. «Código de barras, 2
  /// 034819 273650»).
  final String semanticLabel;

  /// Ancho en píxeles lógicos. Sin él, ocupa el disponible.
  final double? width;

  /// Alto en píxeles lógicos. Sin él, sale del ancho
  /// ([BarcodeDefaults.aspectRatio]).
  final double? height;

  /// Posiciones de [modules] cuyas barras bajan un poco más que las demás (p.
  /// ej. las guardas de un EAN-13).
  final Set<int> tallModules;

  /// Zona en blanco de cada lado, en módulos. La que pide el formato es
  /// necesaria para que se lea.
  final int leadingQuietZone;
  final int trailingQuietZone;

  /// Color de las barras.
  final Color color;

  /// Color del fondo y de las zonas en blanco.
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final double? height = this.height;
    final Widget code = CustomPaint(
      size: Size.infinite,
      painter: BarcodePainter(
        modules: modules,
        tallModules: tallModules,
        leadingQuietZone: leadingQuietZone,
        trailingQuietZone: trailingQuietZone,
        color: color,
        backgroundColor: backgroundColor,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
    );
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: height == null ? AspectRatio(aspectRatio: BarcodeDefaults.aspectRatio, child: code) : code,
      ),
    );
  }
}

/// Pinta los módulos de un código de barras, centrados en el lienzo.
class BarcodePainter extends CustomPainter {
  const BarcodePainter({
    required this.modules,
    this.tallModules = const <int>{},
    this.leadingQuietZone = BarcodeDefaults.quietZone,
    this.trailingQuietZone = BarcodeDefaults.quietZone,
    this.color = BarcodeDefaults.color,
    this.backgroundColor = BarcodeDefaults.backgroundColor,
    this.devicePixelRatio = 1,
  });

  final List<bool> modules;
  final Set<int> tallModules;
  final int leadingQuietZone;
  final int trailingQuietZone;
  final Color color;
  final Color backgroundColor;

  /// Píxeles de la pantalla por píxel lógico, para ajustar los módulos.
  final double devicePixelRatio;

  /// Ancho de un módulo en un lienzo de [width]: un número entero de píxeles
  /// de la pantalla, salvo que no quepa ni uno.
  double moduleWidthFor(double width) {
    final double exact = width / (leadingQuietZone + modules.length + trailingQuietZone);
    final double snapped = (exact * devicePixelRatio).floorToDouble() / devicePixelRatio;
    return snapped > 0 ? snapped : exact;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = backgroundColor);

    final double module = moduleWidthFor(size.width);
    final double total = module * (leadingQuietZone + modules.length + trailingQuietZone);
    final double margin = ((size.width - total) / 2 * devicePixelRatio).floorToDouble() / devicePixelRatio;
    final double start = margin + module * leadingQuietZone;
    final double shortHeight = tallModules.isEmpty ? size.height : size.height * (1 - BarcodeDefaults.tallExtension);
    final Path path = Path();
    int index = 0;
    while (index < modules.length) {
      if (!modules[index]) {
        index++;
        continue;
      }
      // Las barras contiguas van en un solo rectángulo, sin líneas entre ellas.
      final int runStart = index;
      final bool tall = tallModules.contains(index);
      while (index < modules.length && modules[index] && tallModules.contains(index) == tall) {
        index++;
      }
      path.addRect(
        Rect.fromLTWH(start + runStart * module, 0, (index - runStart) * module, tall ? size.height : shortHeight),
      );
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(BarcodePainter oldDelegate) =>
      !listEquals(oldDelegate.modules, modules) ||
      !setEquals(oldDelegate.tallModules, tallModules) ||
      oldDelegate.leadingQuietZone != leadingQuietZone ||
      oldDelegate.trailingQuietZone != trailingQuietZone ||
      oldDelegate.color != color ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
