import 'package:flutter/material.dart';

/// Coloca una imagen de fondo detrás del contenido recibido.
class FondoConImagen extends StatelessWidget {
  const FondoConImagen({
    super.key,
    required this.imagenFondo,
    required this.child,
    this.ajusteImagen = BoxFit.cover,
  });

  final String imagenFondo;
  final Widget child;
  final BoxFit ajusteImagen;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Imagen que ocupa todo el espacio disponible.
        Positioned.fill(child: Image.asset(imagenFondo, fit: ajusteImagen)),

        // Contenido que se muestra encima del fondo.
        child,
      ],
    );
  }
}
