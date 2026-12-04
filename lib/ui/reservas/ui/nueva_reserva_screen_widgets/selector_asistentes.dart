import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Selector de la cantidad de asistentes de una reserva.
class SelectorAsistentes extends StatefulWidget {
  const SelectorAsistentes({
    super.key,
    required this.asistentes,
    required this.aforoMaximo,
    required this.onChanged,
  });

  // Número actual de asistentes.
  final int asistentes;

  // Capacidad máxima del lugar.
  final int aforoMaximo;

  // Comunica a la pantalla el nuevo número seleccionado.
  final ValueChanged<int> onChanged;

  @override
  State<SelectorAsistentes> createState() => _SelectorAsistentesState();
}

class _SelectorAsistentesState extends State<SelectorAsistentes> {
  late final TextEditingController _controlador;

  @override
  void initState() {
    super.initState();
    _controlador = TextEditingController(text: '${widget.asistentes}');
  }

  @override
  void didUpdateWidget(covariant SelectorAsistentes oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Actualizamos el campo cuando cambia el número desde los botones.
    if (oldWidget.asistentes != widget.asistentes &&
        _controlador.text != '${widget.asistentes}') {
      _controlador.text = '${widget.asistentes}';
    }
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  /// Limita la cantidad al intervalo permitido.
  int _limitarCantidad(int cantidad) {
    final maximo = widget.aforoMaximo < 1 ? 1 : widget.aforoMaximo;

    return cantidad.clamp(1, maximo).toInt();
  }

  /// Actualiza el número cuando se escribe en el campo.
  void _cambiarTexto(String texto) {
    final cantidad = int.tryParse(texto);

    // Permitimos que el campo esté temporalmente vacío.
    if (cantidad == null) return;

    widget.onChanged(_limitarCantidad(cantidad));
  }

  /// Confirma y normaliza el número introducido.
  void _confirmarCantidad() {
    final cantidad = int.tryParse(_controlador.text);
    final cantidadFinal = _limitarCantidad(cantidad ?? widget.asistentes);

    widget.onChanged(cantidadFinal);
    _controlador.text = '$cantidadFinal';

    FocusScope.of(context).unfocus();
  }

  /// Incrementa o reduce la cantidad actual.
  void _modificarCantidad(int incremento) {
    final actual = int.tryParse(_controlador.text) ?? widget.asistentes;

    final nuevaCantidad = _limitarCantidad(actual + incremento);

    widget.onChanged(nuevaCantidad);
    _controlador.text = '$nuevaCantidad';
  }

  @override
  Widget build(BuildContext context) {
    final cantidadActual = _limitarCantidad(
      int.tryParse(_controlador.text) ?? widget.asistentes,
    );

    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Text('Número de asistentes')),

            // Disminuir asistentes.
            IconButton(
              tooltip: 'Quitar asistente',
              onPressed: cantidadActual > 1
                  ? () => _modificarCantidad(-1)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),

            // Campo para introducir la cantidad directamente.
            SizedBox(
              width: 65,
              child: TextField(
                controller: _controlador,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _cambiarTexto,
                onSubmitted: (_) => _confirmarCantidad(),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 6,
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            // Aumentar asistentes.
            IconButton(
              tooltip: 'Añadir asistente',
              onPressed: cantidadActual < widget.aforoMaximo
                  ? () => _modificarCantidad(1)
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),

        // Información del aforo máximo.
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Aforo máximo: ${widget.aforoMaximo} personas',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
