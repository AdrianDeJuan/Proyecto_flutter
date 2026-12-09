import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_dependencies.dart';
import '../ui/acceso/ui/login_screen.dart';
import '../ui/acceso/ui/registro_screen.dart';
import '../ui/navegacion/ui/navegacion_principal.dart';
import '../ui/core/ui/estructura/pantalla_error.dart';
import 'redireccion_sesion.dart';
import 'ruta_espacios.dart';
import 'ruta_perfil.dart';
import 'ruta_reservas.dart';
import 'rutas.dart';

/// Crea el único router de la aplicación.
/// Cada funcionalidad declara sus propias rutas en un archivo separado.
/// //Aparentemente las {} hace que un parametro sea opcional nombrado
GoRouter crearRouter(
  AppDependencies dependencias, {
  String ubicacionInicial = Rutas.acceso,
}) {
  //Clave global supongo que es parecido al context indica que este navegador es el global raiz
  final claveRaiz = GlobalKey<NavigatorState>();

  return GoRouter(
    //Opcionales
    navigatorKey: claveRaiz,
    initialLocation: ubicacionInicial,
    debugLogDiagnostics: true,
    //Escucha al viewmodel y si te avisa de un cambio que haya indicado el, comprueba si hay que actualizar la navegacion
    refreshListenable: dependencias.sesionViewModel,
    //La redireccion se lo delega a la funcion redireccionSesion que recibe dos campos el viewmodel y que ruta esta
    //El state es el estado de la ruta que esta
    redirect: (context, state) => redireccionSesion(
      sesionActiva: dependencias.sesionViewModel.haySesion, //Le da un booleano de si esta con sesion o no dependiendo del lugar le redirecionara
      ubicacion: state.uri,
    ),
    //Obligatorio
    routes: [
      GoRoute(path: '/', redirect: (context, _) => Rutas.espacios),
      GoRoute(
        path: Rutas.acceso,
        name: 'acceso',
        builder: (context, state) => LoginScreen(
          //Si la clave cambia crea una nueva instancia, esto sirve por si el usuario esta en acceso e intenta acceder a un lugar que necesite sesion entonces cambia la ruta pero la clave sigue siendo la misma
          key: ValueKey(state.uri.toString()),
          dependencias: dependencias,
          nombreInicial: state.uri.queryParameters['nombre'] ?? '',
          correoInicial: state.uri.queryParameters['correo'] ?? '',
          cuentaCreada: state.uri.queryParameters['cuentaCreada'] == '1',
          destinoPendiente: state.uri.queryParameters['from'],
        ),
      ),
      GoRoute(
        path: Rutas.registro,
        name: 'registro',
        builder: (context, state) => RegistroScreen(
          dependencias: dependencias,
          destinoPendiente: state.uri.queryParameters['from'],
        ),
      ),

      // Alias de las direcciones antiguas para conservar su compatibilidad.
      // GoRoute(
      //   path: Rutas.misReservasAntigua,
      //   redirect: (context, _) => Rutas.reservas,
      // ),
      //Analizar con detalle esta ruta mas adelante
      // GoRoute(
      //   path: Rutas.confirmacionAntigua,
      //   redirect: (context, state) =>
      // Rutas.reserva(state.pathParameters['reservaId']!),
      // ),
      StatefulShellRoute.indexedStack(
        builder: (context, _, navigationShell) =>
            NavegacionPrincipal(navigationShell: navigationShell),
        branches: [
          //Necesitamos la clave para pasarla a los hijos para que sepan en que parte del navegador estan y no desaparezca la barra de navegacion
          StatefulShellBranch(
            routes: [
              rutaEspacios(dependencias: dependencias, claveRaiz: claveRaiz),
            ],
          ),
          StatefulShellBranch(
            routes: [
              rutaReservas(dependencias: dependencias, claveRaiz: claveRaiz),
            ],
          ),
          //No necesita clave raiz porque solo es una ruta en el caso de que añadieramos mas si que lo necesitaria
          StatefulShellBranch(routes: [rutaPerfil(dependencias)]),
        ],
      ),
    ],
    errorBuilder: (context, _) => PantallaError(
      titulo: 'Página no encontrada',
      mensaje:
          'La dirección que has introducido no existe o ya no está disponible.',
      textoBoton: 'Volver al catálogo',
      onPressed: () => context.go(Rutas.espacios),
    ),
  );
}
