import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_dependencies.dart';
import '../ui/core/ui/estructura/pantalla_error.dart';
import '../ui/espacios/ui/espacio_detalle_screen.dart';
import '../ui/espacios/ui/espacios_screen.dart';
import '../ui/reservas/ui/nueva_reserva_screen.dart';
import '../ui/reservas/ui/revision_reserva_screen.dart';
import 'rutas.dart';

/// Rutas del catálogo y el detalle (públicos), formulario y revisión (privados).
GoRoute rutaEspacios({
  required AppDependencies dependencias,
  required GlobalKey<NavigatorState> claveRaiz,
}) {
  return GoRoute(
    path: Rutas.espacios,
    name: 'espacios',
    builder: (context, _) => EspaciosScreen(
      viewModel: dependencias.espaciosViewModel,
    ),
    routes: [
      GoRoute(
        path: ':id',
        name: 'detalleEspacio',
        builder: (context, state) {
          final espacioId = state.pathParameters['id']!;
          final lugarId = state.uri.queryParameters['lugarId'];
          final espacio = dependencias.espaciosRepository.obtenerPorId(espacioId);

          if (espacio == null) {
            return PantallaError(
              titulo: 'Espacio no encontrado',
              mensaje: 'No existe el espacio solicitado.',
              textoBoton: 'Volver al catálogo',
              onPressed: () => context.go(Rutas.espacios),
            );
          }

          final viewModel = dependencias.crearDetalleEspacioViewModel(
            espacioId: espacioId,
          );

          if (lugarId != null &&
              espacio.lugares.any((lugar) => lugar.id == lugarId)) {
            viewModel.seleccionarLugar(lugarId);
          }

          return DetalleEspacioScreen(
            viewModel: viewModel,
            dependencias: dependencias,
          );
        },
        routes: [
          GoRoute(
            path: 'reservar',
            name: 'nuevaReserva',
            parentNavigatorKey: claveRaiz,
            builder: (context, state) {
              final espacioId = state.pathParameters['id']!;
              final lugarId = state.uri.queryParameters['lugarId'];
              final espacio = dependencias.espaciosRepository.obtenerPorId(
                espacioId,
              );

              if (espacio == null) {
                return PantallaError(
                  titulo: 'Espacio no encontrado',
                  mensaje: 'No existe el espacio solicitado.',
                  textoBoton: 'Volver al catálogo',
                  onPressed: () => context.go(Rutas.espacios),
                );
              }

              if (lugarId == null ||
                  !espacio.lugares.any((lugar) => lugar.id == lugarId)) {
                return PantallaError(
                  titulo: 'Lugar no encontrado',
                  mensaje: 'Selecciona un lugar válido de este espacio.',
                  textoBoton: 'Volver al espacio',
                  onPressed: () => context.go(Rutas.espacio(espacioId)),
                );
              }

              final viewModel = dependencias.obtenerOCrearBorradorReserva(
                lugarId: lugarId,
              );

              return NuevaReservaScreen(
                viewModel: viewModel,
                dependencias: dependencias,
              );
            },
            routes: [
              GoRoute(
                path: 'revision',
                name: 'revisionReserva',
                parentNavigatorKey: claveRaiz,
                redirect: (context, state) {
                  final espacioId = state.pathParameters['id']!;
                  final lugarId = state.uri.queryParameters['lugarId'];
                  final espacio = dependencias.espaciosRepository.obtenerPorId(
                    espacioId,
                  );

                  // El builder mostrará el error si el espacio no existe.
                  if (espacio == null) return null;

                  if (lugarId == null ||
                      !dependencias.tieneBorradorReservaValido(
                        espacioId: espacioId,
                        lugarId: lugarId,
                      )) {
                    return Rutas.formularioReserva(
                      espacioId,
                      lugarId: lugarId,
                    );
                  }
                  return null;
                },
                builder: (context, state) {
                  final espacioId = state.pathParameters['id']!;
                  final lugarId = state.uri.queryParameters['lugarId'];
                  final espacio = dependencias.espaciosRepository.obtenerPorId(
                    espacioId,
                  );

                  if (espacio == null) {
                    return PantallaError(
                      titulo: 'Espacio no encontrado',
                      mensaje: 'No existe el espacio solicitado.',
                      textoBoton: 'Volver al catálogo',
                      onPressed: () => context.go(Rutas.espacios),
                    );
                  }

                  if (lugarId == null ||
                      !dependencias.tieneBorradorReservaValido(
                        espacioId: espacioId,
                        lugarId: lugarId,
                      )) {
                    return PantallaError(
                      titulo: 'Borrador no disponible',
                      mensaje:
                          'Vuelve al formulario para preparar una nueva reserva.',
                      textoBoton: 'Volver al formulario',
                      onPressed: () => context.go(
                        Rutas.formularioReserva(
                          espacioId,
                          lugarId: lugarId,
                        ),
                      ),
                    );
                  }

                  final viewModel = dependencias.obtenerOCrearBorradorReserva(
                    lugarId: lugarId,
                  );

                  return RevisionReservaScreen(
                    viewModel: viewModel,
                    dependencias: dependencias,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
