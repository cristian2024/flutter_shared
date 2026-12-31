# barcode_display

Dibuja un código de barras lineal. Widget agnóstico: recibe los módulos ya calculados y no sabe de formatos, así que sirve para EAN-13 o cualquier otro código lineal. No usa librerías de terceros.

## Uso

Con el paquete `ean13` para calcular las barras:

```dart
final Ean13 code = Ean13.parse('2034819273650');

AppBarcode(
  modules: code.modules,
  tallModules: Ean13Layout.guardModules,
  leadingQuietZone: Ean13Layout.leadingQuietZone,
  trailingQuietZone: Ean13Layout.trailingQuietZone,
  semanticLabel: 'Código de barras, ${code.grouped}',
  width: 232,
)
```

| Parámetro | Por defecto | |
| :--- | :--- | :--- |
| `modules` | | Barras (`true`) y espacios (`false`), de izquierda a derecha. |
| `semanticLabel` | | Lo que anuncia el lector de pantalla. |
| `width` / `height` | ancho disponible / según el ancho | En píxeles lógicos. |
| `tallModules` | ninguno | Posiciones de las barras que bajan más (p. ej. las guardas de un EAN-13). |
| `leadingQuietZone` / `trailingQuietZone` | 11 | Zona en blanco de cada lado, en módulos. |
| `color` / `backgroundColor` | negro / blanco | Se mantienen en el tema oscuro: muchos lectores no leen un código invertido. |

Cada módulo mide un número entero de píxeles de la pantalla, para que las barras no salgan desiguales. `BarcodePainter` es el `CustomPainter`, para usarlo suelto, y `BarcodeDefaults`, los valores por defecto.

El número que suele ir debajo lo pone quien lo usa.

## Tests

```sh
flutter test
```
