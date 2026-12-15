import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/app_theme.dart';

/// Agrupa contenido relacionado bajo un título común.
/// Se utiliza en distintas pantallas para mantener una jerarquía visual uniforme.
class TarjetaSeccion extends StatelessWidget {
  const TarjetaSeccion({
    super.key,
    required this.titulo,
    required this.child,
    this.icono,
  });

  final String titulo;
  final Widget child;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabecera azul con título blanco e icono dorado.
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: AppTheme.colorAppBar,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                if (icono != null) ...[
                  Icon(
                    icono,
                    size: 21,
                    color: AppTheme.colorBotonPrincipal,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Fondo marfil que separa el contenido de la imagen de fondo.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.colorFormulario,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.colorBordeFormulario),
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: AppTheme.colorTexto),
              child: IconTheme(
                data: const IconThemeData(color: AppTheme.colorTexto),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
