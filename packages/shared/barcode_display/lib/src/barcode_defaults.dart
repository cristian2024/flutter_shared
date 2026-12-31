import 'package:flutter/widgets.dart';

/// Valores por defecto de [AppBarcode] y [BarcodePainter].
abstract final class BarcodeDefaults {
  /// Barras en negro: muchos lectores no leen un código invertido.
  static const Color color = Color(0xFF000000);

  /// Fondo y zonas en blanco.
  static const Color backgroundColor = Color(0xFFFFFFFF);

  /// Zona en blanco de cada lado, en módulos. Es la más ancha que piden los
  /// formatos habituales (Code 128 pide 10 y EAN-13, 11 y 7).
  static const int quietZone = 11;

  /// Ancho entre alto, con las zonas en blanco.
  static const double aspectRatio = 2.5;

  /// Parte del alto que bajan de más las barras largas.
  static const double tallExtension = 0.08;
}
