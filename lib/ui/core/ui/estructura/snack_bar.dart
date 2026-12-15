import 'package:flutter/material.dart';

/// Muestra un mensaje breve en la parte inferior de la pantalla.
void mostrarSnackBar(BuildContext context, String mensaje) {
  final messenger = ScaffoldMessenger.of(context);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
}
