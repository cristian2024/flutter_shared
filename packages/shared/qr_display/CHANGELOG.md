# Changelog

## 0.1.1 - 2026-12-31

### Interno

- El paquete pasa de home_tasks a flutter_shared, con la misma API. Admite cualquier versión compatible de `qr` 4, para no forzar una concreta a cada proyecto.

## 0.1.0 - 2026-10-31

### Añadido

- `AppQrCode`: widget agnóstico que dibuja un texto como código QR cuadrado, con etiqueta para el lector de pantalla, lado fijo o el ancho disponible, colores (negro sobre blanco por defecto, también en tema oscuro) y margen en módulos (4 por defecto).
- `QrMatrix.encode`: codifica un texto en los módulos del QR con un `QrErrorLevel` (`medium` por defecto). Lanza `ArgumentError` si no cabe.
- `QrDefaults`: colores (negro sobre blanco) y margen (4 módulos) por defecto de `AppQrCode` y `QrPainter`.
- `QrPainter`: `CustomPainter` que pinta una `QrMatrix` centrada, para usarla fuera de `AppQrCode`.
- README del paquete.
