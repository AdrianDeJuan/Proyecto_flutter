import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Selector de la cantidad de asistentes de una reserva.
class SelectorAsistentes extends StatefulWidget {
  const SelectorAsistentes({
    super.key,
    required this.asistentes,
    required this.aforoMaximo,
    required this.onChanged,
    required this.valorInicial,
    this.validator,
    this.onDirtyChanged,
  });

  final int asistentes;
  final int aforoMaximo;
  final int valorInicial;
  final ValueChanged<int> onChanged;
  final String? Function(int?)? validator;
  final ValueChanged<bool>? onDirtyChanged;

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

  bool _esCantidadValida(int? cantidad) {
    return cantidad != null && cantidad >= 1 && cantidad <= widget.aforoMaximo;
  }

  void _notificarSiHayCambios(String texto) {
    final cantidad = int.tryParse(texto);
    widget.onDirtyChanged?.call(cantidad != widget.valorInicial);
  }

  void _cambiarTexto(String texto) {
    _notificarSiHayCambios(texto);
    final cantidad = int.tryParse(texto);
    if (!_esCantidadValida(cantidad)) return;
    widget.onChanged(cantidad!);
  }

  void _confirmarCantidad() {
    final cantidad = int.tryParse(_controlador.text);
    if (!_esCantidadValida(cantidad)) {
      FocusScope.of(context).unfocus();
      return;
    }

    widget.onChanged(cantidad!);
    _controlador.text = '$cantidad';
    _notificarSiHayCambios(_controlador.text);
    FocusScope.of(context).unfocus();
  }

  void _modificarCantidad(int incremento) {
    final maximo = widget.aforoMaximo < 1 ? 1 : widget.aforoMaximo;
    final cantidadIntroducida =
        int.tryParse(_controlador.text) ?? widget.asistentes;
    final actual = cantidadIntroducida.clamp(1, maximo).toInt();
    final nuevaCantidad = (actual + incremento).clamp(1, maximo).toInt();

    widget.onChanged(nuevaCantidad);
    _controlador.text = '$nuevaCantidad';
    _notificarSiHayCambios(_controlador.text);
  }

  @override
  Widget build(BuildContext context) {
    final cantidadActual = int.tryParse(_controlador.text) ?? widget.asistentes;
    final maximo = widget.aforoMaximo < 1 ? 1 : widget.aforoMaximo;

    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Text('Número de asistentes')),
            IconButton(
              tooltip: 'Quitar asistente',
              onPressed: cantidadActual > 1 ? () => _modificarCantidad(-1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 76,
              child: TextFormField(
                controller: _controlador,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (valor) => widget.validator?.call(
                  int.tryParse(valor ?? ''),
                ),
                onChanged: _cambiarTexto,
                onFieldSubmitted: (_) => _confirmarCantidad(),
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
            IconButton(
              tooltip: 'Añadir asistente',
              onPressed: cantidadActual < maximo
                  ? () => _modificarCantidad(1)
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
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
