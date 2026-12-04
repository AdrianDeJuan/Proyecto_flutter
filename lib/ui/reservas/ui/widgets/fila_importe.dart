import 'package:flutter/material.dart';

/// Muestra un concepto y su importe en un desglose económico.
class FilaImporte extends StatelessWidget {
  const FilaImporte({
    super.key,
    required this.concepto,
    required this.importe,
    this.destacado = false,
  });

  // Concepto al que corresponde el importe.
  final String concepto;

  // Importe que se mostrará.
  final String importe;

  // Indica si se debe destacar visualmente la fila.
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(
      fontWeight: destacado ? FontWeight.bold : FontWeight.normal,
      fontSize: destacado ? 17 : 14,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(concepto, style: estilo)),
        const SizedBox(width: 12),
        Text(importe, style: estilo),
      ],
    );
  }
}
