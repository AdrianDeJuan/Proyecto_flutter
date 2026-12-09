import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/app_dependencies.dart';
import 'package:flutter_proyecto_reservar_espacios/app_theme.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/app_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/error_inicializacion_app.dart';
import 'package:go_router/go_router.dart';

const _rutaInicial = String.fromEnvironment(
  'RUTA_INICIAL',
  defaultValue: Rutas.acceso,
);

void main() {
  // Permitimos que push() actualice la URL del navegador.
  GoRouter.optionURLReflectsImperativeAPIs = true;

  late final Widget aplicacion;

  try {
    // Creamos las dependencias compartidas.
    final dependencias = AppDependencies();

    // Creamos una única instancia del router.
    final router = crearRouter(dependencias, ubicacionInicial: _rutaInicial);

    aplicacion = ReservaEspaciosApp(router: router);
  } catch (error, stackTrace) {
    debugPrint('Error al iniciar la aplicación: $error');
    debugPrintStack(stackTrace: stackTrace);

    aplicacion = const ErrorInicializacionApp();
  }

  runApp(aplicacion);
}

/// Widget raíz de la aplicación.
class ReservaEspaciosApp extends StatefulWidget {
  const ReservaEspaciosApp({super.key, required this.router});

  final GoRouter router;

  @override
  State<ReservaEspaciosApp> createState() => _ReservaEspaciosAppState();
}

class _ReservaEspaciosAppState extends State<ReservaEspaciosApp> {
  @override
  void dispose() {
    widget.router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Reserva de espacios',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.tema,
      routerConfig: widget.router,
    );
  }
}
