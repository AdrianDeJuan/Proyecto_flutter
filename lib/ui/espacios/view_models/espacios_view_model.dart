import 'package:flutter/foundation.dart';

import '../../../data/repositories/espacios_repository.dart';
import '../../../domain/models/espacio.dart';
import '../models/resumen_tarjeta_espacio.dart';

/// Prepara el catálogo, la búsqueda y los filtros de espacios.
class EspaciosViewModel extends ChangeNotifier {
  EspaciosViewModel({required EspaciosRepository repository})
    : _repository = repository;

  final EspaciosRepository _repository;
  String _busqueda = '';
  String? _ubicacionSeleccionada;
  String? _actividadSeleccionada;
  bool _soloDestacados = false;

  List<Espacio> get espacios => _repository.obtenerTodos();
  String get busqueda => _busqueda;
  String? get ubicacionSeleccionada => _ubicacionSeleccionada;
  String? get actividadSeleccionada => _actividadSeleccionada;
  bool get soloDestacados => _soloDestacados;

  List<String> get ubicacionesDisponibles {
    //To set descarta los valores repetidos de la lista
    final valores =
        espacios.map((espacio) => espacio.ubicacion).toSet().toList()..sort();

    //El sort ordena alfabeticamente las ubicaciones y usa .. para referirse a la lista anterior sin que tengamos que escribirlo de nuevo es decir seria lo mismo a valores.sort()
    return List.unmodifiable(valores);
  }

  List<String> get actividadesDisponibles {
    final valores = <String>{};
    for (final espacio in espacios) {
      for (final lugar in espacio.lugares) {
        valores.addAll(lugar.actividades);
      }
    }
    final resultado = valores.toList()..sort();
    return List.unmodifiable(resultado);
  }

  bool get hayFiltrosActivos =>
      _busqueda.trim().isNotEmpty ||
      _ubicacionSeleccionada != null ||
      _actividadSeleccionada != null ||
      _soloDestacados;

  /// Devuelve los espacios que cumplen simultáneamente búsqueda y filtros.
  List<Espacio> get espaciosFiltrados {
    final texto = _busqueda.trim().toLowerCase();

    return List.unmodifiable(
      //El where es como un map pero solo lo pondra en la lista el espacio en caso que devuelva true
      //El map transforma objetos en widgets (Tampoco tiene que ser precisamente widgets puede usarse para listas tambien)
      espacios.where((espacio) {
        if (_soloDestacados && !espacio.destacado) return false;
        if (_ubicacionSeleccionada != null &&
            espacio.ubicacion != _ubicacionSeleccionada) {
          return false;
        }
        if (_actividadSeleccionada != null &&
            !espacio.lugares.any(
              (lugar) => lugar.actividades.any(
                (actividad) => actividad == _actividadSeleccionada,
              ),
            )) {
          return false;
        }
        if (texto.isEmpty) return true;

        final coincideEspacio =
            espacio.nombre.toLowerCase().contains(texto) ||
            espacio.ubicacion.toLowerCase().contains(texto);

        //Con que uno sea verdadero devuelve true (any)
        final coincideLugar = espacio.lugares.any((lugar) {
          return lugar.nombre.toLowerCase().contains(texto) ||
              lugar.descripcion.toLowerCase().contains(texto) ||
              lugar.actividades.any(
                (actividad) => actividad.toLowerCase().contains(texto),
              );
        });

        return coincideEspacio || coincideLugar;
      }),
    );
  }

  /// Prepara las actividades, tarifas y aforos que muestra la tarjeta.
  /// La vista recibe estos datos ya agrupados y no calcula agregaciones.
  ResumenTarjetaEspacio resumenDe(Espacio espacio) {
    final actividades = <String>{};
    for (final lugar in espacio.lugares) {
      actividades.addAll(lugar.actividades);
    }

    final monedas = espacio.lugares.map((lugar) => lugar.moneda).toSet();
    final precios = espacio.lugares
        .map((lugar) => lugar.precioHoraCentimos)
        .toList();
    final preciosComparables = monedas.length == 1 ? precios : <int>[];
    final aforos = espacio.lugares.map((lugar) => lugar.aforo).toList();

    return ResumenTarjetaEspacio(
      actividades: List.unmodifiable(actividades),
      // .reduce compara todos los valores y saca el valor mas acorde a la condicional comparandolo con todos los de la lista
      precioMinimoCentimos: preciosComparables.isEmpty
          ? null
          : preciosComparables.reduce((a, b) => a < b ? a : b),
      precioMaximoCentimos: preciosComparables.isEmpty
          ? null
          : preciosComparables.reduce((a, b) => a > b ? a : b),
      moneda: monedas.length == 1 ? monedas.first : null,
      aforoMinimo: aforos.isEmpty
          ? null
          : aforos.reduce((a, b) => a < b ? a : b),
      aforoMaximo: aforos.isEmpty
          ? null
          : aforos.reduce((a, b) => a > b ? a : b),
    );
  }

  void cambiarBusqueda(String texto) {
    _busqueda = texto;
    notifyListeners();
  }

  void cambiarUbicacion(String? ubicacion) {
    _ubicacionSeleccionada = ubicacion == null || ubicacion == 'Todas'
        ? null
        : ubicacion;
    notifyListeners();
  }

  void cambiarActividad(String? actividad) {
    _actividadSeleccionada = actividad == null || actividad == 'Todas'
        ? null
        : actividad;
    notifyListeners();
  }

  void cambiarSoloDestacados(bool valor) {
    _soloDestacados = valor;
    notifyListeners();
  }

  void limpiarFiltros() {
    _busqueda = '';
    _ubicacionSeleccionada = null;
    _actividadSeleccionada = null;
    _soloDestacados = false;
    notifyListeners();
  }
}
