import 'package:go_router/go_router.dart';

import '../app_dependencies.dart';
import '../ui/perfil/ui/perfil_screen.dart';
import 'rutas.dart';

/// Ruta de perfil del usuario que mantiene la sesión actual.
GoRoute rutaPerfil(AppDependencies dependencias) {
  return GoRoute(
    path: Rutas.perfil,
    name: 'perfil',
    builder: (context, _) => PerfilScreen(
      viewModel: dependencias.perfilViewModel,
      dependencias: dependencias,
    ),
  );
}
