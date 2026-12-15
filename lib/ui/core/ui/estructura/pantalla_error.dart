import 'package:flutter/material.dart';

import 'fondo_con_imagen.dart';

/// Pantalla común para errores que necesitan ofrecer una acción al usuario.
class PantallaError extends StatelessWidget {
  const PantallaError({
    super.key,
    required this.titulo,
    required this.mensaje,
    required this.textoBoton,
    required this.onPressed,
  });

  final String titulo;
  final String mensaje;
  final String textoBoton;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        automaticallyImplyLeading: false,
      ),
      body: FondoConImagen(
        imagenFondo: 'assets/images/Mapa_Kalos3.png',
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                color: Colors.white,
                elevation: 4,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 56,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        mensaje,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: onPressed,
                        child: Text(textoBoton),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
