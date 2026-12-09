import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_dependencies.dart';
import '../ui/core/ui/estructura/pantalla_error.dart';
import '../ui/reservas/ui/confirmacion_reserva_screen.dart';
import '../ui/reservas/ui/mis_reservas_screen.dart';
import 'rutas.dart';

/// Lista de reservas y detalle/confirmación de una reserva propia.
GoRoute rutaReservas({
  required AppDependencies dependencias,
  required GlobalKey<NavigatorState> claveRaiz,
}) {
  return GoRoute(
    path: Rutas.reservas,
    name: 'misReservas',
    builder: (context, _) => MisReservasScreen(
      viewModel: dependencias.misReservasViewModel,
    ),
    routes: [
      GoRoute(
        path: ':reservaId',
        name: 'detalleReserva',
        parentNavigatorKey: claveRaiz,
        builder: (context, state) {
          final usuario = dependencias.sesionViewModel.usuarioActual;
          if (usuario == null) {
            return PantallaError(
              titulo: 'Reserva no disponible',
              mensaje: 'No podemos mostrar la información de esta reserva.',
              textoBoton: 'Volver al catálogo',
              onPressed: () => context.go(Rutas.espacios),
            );
          }

          final viewModel = dependencias.crearConfirmacionReservaViewModel(
            reservaId: state.pathParameters['reservaId']!,
            usuarioId: usuario.id,
          );
          return ConfirmacionReservaScreen(viewModel: viewModel);
        },
      ),
    ],
  );
}
