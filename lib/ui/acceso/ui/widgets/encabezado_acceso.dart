import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/acceso/ui/widgets/imagen_decorativa.dart';

/// Encabezado visual compartido por Login y Registro.
class EncabezadoAcceso extends StatelessWidget {
  const EncabezadoAcceso({super.key, required this.titulo});

  // Texto que aparecerá en el centro del encabezado.
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const ImagenDecorativa(
          rutaImagen: 'assets/images/pokeball.png',
          ancho: 60,
          opacidad: 1.0,
        ),

        const SizedBox(width: 8),

        // El título ocupa el espacio disponible.
        Expanded(
          child: Text(
            titulo,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),

        const SizedBox(width: 8),

        const ImagenDecorativa(
          rutaImagen: 'assets/images/reshiram&zekrom.png',
          ancho: 60,
          opacidad: 1.0,
        ),
      ],
    );
  }
}
