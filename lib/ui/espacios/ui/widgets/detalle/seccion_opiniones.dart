import 'package:flutter/material.dart';

import 'package:flutter_proyecto_reservar_espacios/domain/models/comentario.dart';
import 'package:flutter_proyecto_reservar_espacios/utils/formato_utils.dart';

/// Sección que presenta las opiniones y permite añadir una nueva.
class SeccionOpiniones extends StatefulWidget {
  const SeccionOpiniones({
    super.key,
    required this.comentarios,
    required this.puntuacionMedia,
    required this.numeroOpiniones,
    required this.onPublicar,
  });

  // Opiniones que se mostrarán.
  final List<Comentario> comentarios;

  // Puntuación media del espacio.
  final double? puntuacionMedia;

  // Número total de opiniones.
  final int numeroOpiniones;

  // Acción que ejecutará la pantalla al publicar una opinión.
  final void Function(String texto, int puntuacion) onPublicar;

  @override
  State<SeccionOpiniones> createState() => _SeccionOpinionesState();
}

class _SeccionOpinionesState extends State<SeccionOpiniones> {
  // Controla el texto introducido.
  final TextEditingController _comentarioController = TextEditingController();

  // Puntuación seleccionada para la nueva opinión.
  int _puntuacion = 5;

  @override
  void dispose() {
    _comentarioController.dispose();
    super.dispose();
  }

  /// Envía la opinión a la pantalla mediante el callback.
  void _publicarOpinion() {
    final texto = _comentarioController.text.trim();

    if (texto.isEmpty) return;

    widget.onPublicar(texto, _puntuacion);

    _comentarioController.clear();
  }

  /// Construye las estrellas de la puntuación media.
  Widget _construirEstrellas(double puntuacion) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (indice) {
        final valor = indice + 1;

        final icono = puntuacion >= valor
            ? Icons.star
            : puntuacion > indice
            ? Icons.star_half
            : Icons.star_border;

        return Icon(icono, color: Colors.amber, size: 19);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comentarios = widget.comentarios;
    final puntuacionMedia = widget.puntuacionMedia;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Resumen de las valoraciones.
        if (comentarios.isEmpty || puntuacionMedia == null)
          const Text('Sin valoraciones')
        else ...[
          Row(
            children: [
              Text(
                puntuacionMedia.toStringAsFixed(1),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _construirEstrellas(puntuacionMedia),
                  Text('${widget.numeroOpiniones} opiniones'),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Opiniones publicadas.
          ...comentarios.map((comentario) => _TarjetaOpinion(comentario)),
        ],

        const SizedBox(height: 16),

        // Formulario para añadir una opinión.
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Añadir una opinión',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                // Selección de la puntuación.
                Row(
                  children: List.generate(5, (indice) {
                    final numero = indice + 1;

                    return IconButton(
                      tooltip: '$numero estrellas',
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        setState(() {
                          _puntuacion = numero;
                        });
                      },
                      icon: Icon(
                        numero <= _puntuacion ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                      ),
                    );
                  }),
                ),

                // Texto de la opinión.
                TextField(
                  controller: _comentarioController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Escribe tu comentario',
                    alignLabelWithHint: true,
                  ),
                ),

                const SizedBox(height: 10),

                // Botón para publicar.
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _publicarOpinion,
                    icon: const Icon(Icons.send),
                    label: const Text('Publicar opinión'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Tarjeta individual que presenta una opinión.
class _TarjetaOpinion extends StatelessWidget {
  const _TarjetaOpinion(this.comentario);

  final Comentario comentario;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    comentario.autor.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  formatearFecha(comentario.fecha),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),

            const SizedBox(height: 6),

            Row(
              children: List.generate(5, (indice) {
                return Icon(
                  indice < comentario.puntuacion
                      ? Icons.star
                      : Icons.star_border,
                  color: Colors.amber,
                  size: 17,
                );
              }),
            ),

            const SizedBox(height: 8),

            Text(comentario.texto),
          ],
        ),
      ),
    );
  }
}
