import '../models/espacio_dto.dart' as datos;
import '../models/lugar_dto.dart' as datosLugar;
import '../models/servicio_extra_dto.dart' as datosServicio;
import '../services/datos_simulados_service.dart';

import '../../domain/models/contacto_local.dart';
import '../../domain/models/espacio.dart' as dominio;
import '../../domain/models/lugar.dart' as dominioLugar;
import '../../domain/models/servicio_extra.dart';

/// Consulta los espacios y convierte sus DTO a modelos de dominio.
class EspaciosRepository {
  EspaciosRepository({required DatosSimuladosService service}) {
    final espaciosDto = service.leerEspacios();

    // Comprobamos los identificadores y datos de los espacios.
    final identificadoresEspacios = <String>{};
    final identificadoresLugares = <String>{};

    for (final espacio in espaciosDto) {
      if (espacio.id.trim().isEmpty ||
          !identificadoresEspacios.add(espacio.id)) {
        throw StateError('Hay un identificador de espacio vacío o duplicado.');
      }

      if (espacio.nombre.trim().isEmpty) {
        throw FormatException(
          'El espacio ${espacio.id} no tiene un nombre válido.',
        );
      }

      if (espacio.lugares.isEmpty) {
        throw FormatException(
          'El espacio ${espacio.id} no contiene lugares reservables.',
        );
      }

      // Comprobamos los lugares de cada espacio.
      for (final lugar in espacio.lugares) {
        if (lugar.id.trim().isEmpty || !identificadoresLugares.add(lugar.id)) {
          throw StateError(
            'Hay un identificador de lugar vacío o duplicado: ${lugar.id}.',
          );
        }

        if (lugar.nombre.trim().isEmpty ||
            lugar.aforo <= 0 ||
            lugar.precioHoraCentimos < 0 ||
            lugar.moneda.trim().isEmpty) {
          throw FormatException(
            'Los datos del lugar ${lugar.id} no son válidos.',
          );
        }
      }
    }

    // Convertimos los DTO una sola vez al crear el repositorio.
    _espacios = List.unmodifiable(espaciosDto.map(_aDominio));
  }

  // Lista privada e inmodificable desde fuera del repositorio.
  late final List<dominio.Espacio> _espacios;

  /// Devuelve todos los espacios.
  List<dominio.Espacio> obtenerTodos() => _espacios;

  /// Busca un espacio por su identificador.
  dominio.Espacio? obtenerPorId(String id) {
    for (final espacio in _espacios) {
      if (espacio.id == id) return espacio;
    }
    return null;
  }

  /// Busca un lugar por su identificador.
  dominioLugar.Lugar? obtenerLugarPorId(String id) {
    for (final espacio in _espacios) {
      for (final lugar in espacio.lugares) {
        if (lugar.id == id) return lugar;
      }
    }
    return null;
  }

  /// Busca el espacio al que pertenece un lugar.
  dominio.Espacio? obtenerEspacioPorLugarId(String lugarId) {
    for (final espacio in _espacios) {
      for (final lugar in espacio.lugares) {
        if (lugar.id == lugarId) return espacio;
      }
    }
    return null;
  }

  /// Convierte un DTO de espacio en un modelo de dominio.
  static dominio.Espacio _aDominio(datos.EspacioDto dto) {
    return dominio.Espacio(
      id: dto.id,
      nombre: dto.nombre,
      descripcion: dto.descripcion,
      ubicacion: dto.ubicacion,
      horario: dto.horario,
      condicionesUso: dto.condicionesUso,
      imagenAsset: dto.imagenAsset,
      imagenesAssets: List.unmodifiable(dto.imagenesAssets),
      sitioWeb: dto.sitioWeb,
      contacto: ContactoLocal(
        id: dto.contacto.id,
        nombre: dto.contacto.nombre,
        telefono: dto.contacto.telefono,
        correo: dto.contacto.correo,
      ),
      destacado: dto.destacado,
      lugares: List.unmodifiable(dto.lugares.map(_lugarADominio)),
    );
  }

  /// Convierte un DTO de lugar en un modelo de dominio.
  static dominioLugar.Lugar _lugarADominio(datosLugar.LugarDto dto) {
    return dominioLugar.Lugar(
      id: dto.id,
      nombre: dto.nombre,
      descripcion: dto.descripcion,
      aforo: dto.aforo,
      serviciosDisponibles: List.unmodifiable(
        dto.serviciosDisponibles.map(_servicioADominio),
      ),
      actividades: List.unmodifiable(dto.actividades),
      equipamiento: List.unmodifiable(dto.equipamiento),
      precioHoraCentimos: dto.precioHoraCentimos,
      moneda: dto.moneda,
    );
  }

  /// Convierte un servicio extra DTO a dominio.
  static ServicioExtra _servicioADominio(datosServicio.ServicioExtraDto dto) {
    return ServicioExtra(
      id: dto.id,
      nombre: dto.nombre,
      descripcion: dto.descripcion,
      precioCentimos: dto.precioCentimos,
    );
  }

  /// Convierte el enum de datos al enum equivalente del dominio.
}
