import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/app_theme.dart';

/// Contenedor visual compartido por Login y Registro.
class ContenedorAcceso extends StatelessWidget {
  const ContenedorAcceso({
    super.key,
    required this.child,
    this.maxWidth = 420,
    this.paddingExterior = const EdgeInsets.all(24),
  });

  // Contenido que se mostrará dentro de la tarjeta.
  final Widget child;

  // Anchura máxima del formulario.
  final double maxWidth;

  // Separación entre la tarjeta y los bordes de la pantalla.
  final EdgeInsetsGeometry paddingExterior;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Imagen de fondo.
        Image.asset('assets/images/Mapa_Kalos.png', fit: BoxFit.fill),

        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: paddingExterior,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Card(
                  color: AppTheme.colorFormulario,
                  surfaceTintColor: Colors.transparent,
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(
                      color: AppTheme.colorBordeFormulario,
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
