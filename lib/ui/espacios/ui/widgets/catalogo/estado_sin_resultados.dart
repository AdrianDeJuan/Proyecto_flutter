import 'package:flutter/material.dart';

/// Muestra un mensaje cuando el catálogo no contiene resultados.
class EstadoSinResultados extends StatelessWidget {
  const EstadoSinResultados({
    super.key,
    required this.hayFiltros,
    required this.onLimpiarFiltros,
  });

  final bool hayFiltros;
  final VoidCallback onLimpiarFiltros;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Card(
                color: Colors.white,
                elevation: 3,
                margin: const EdgeInsets.all(20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_outlined,
                        size: 48,
                        color: colores.primary,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        hayFiltros
                            ? 'No hay espacios con esos criterios.'
                            : 'No se han encontrado espacios.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colores.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (hayFiltros) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Prueba a cambiar la búsqueda o limpiar los filtros.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colores.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: onLimpiarFiltros,
                          icon: const Icon(Icons.filter_alt_off_outlined),
                          label: const Text('Limpiar filtros'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
