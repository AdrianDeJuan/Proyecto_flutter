import '../models/espacio_dto.dart' as datos;
import '../models/lugar_dto.dart' as datosLugar;
import '../models/servicio_extra_dto.dart' as datosServicio;
import '../services/datos_simulados_service.dart';

import '../../domain/models/contacto_local.dart';
import '../../domain/models/espacio.dart' as dominio;
import '../../domain/models/lugar.dart' as dominioLugar;
import '../../domain/models/servicio_extra.dart';

/// Obtiene los espacios de la fuente de datos, valida sus relaciones
/// y convierte sus DTO a modelos de dominio.
class EspaciosRepository {
  EspaciosRepository({required DatosSimuladosService service}) {
    final espaciosDto = service.leerEspacios();

    //{} es un set es decir no permite duplicados en la lista y [] lista normal que si permite
    final identificadoresEspacios = <String>{};
    final identificadoresLugares = <String>{};

    for (final espacio in espaciosDto) {
      if (espacio.id.trim().isEmpty ||
          !identificadoresEspacios.add(espacio.id)) {
        throw StateError('Hay un identificador de espacio vacío o duplicado.');
      }

      if (espacio.nombre.trim().isEmpty || espacio.ubicacion.trim().isEmpty) {
        throw FormatException(
          'El espacio ${espacio.id} no tiene nombre o ubicación válidos.',
        );
      }

      if (espacio.lugares.isEmpty) {
        throw FormatException(
          'El espacio ${espacio.id} no contiene lugares reservables.',
        );
      }

      // El contacto forma parte de los datos generales del espacio.
      final contacto = espacio.contacto;
      if (contacto.id.trim().isEmpty ||
          contacto.nombre.trim().isEmpty ||
          contacto.telefono.trim().isEmpty ||
          contacto.correo.trim().isEmpty) {
        throw FormatException(
          'Los datos de contacto del espacio ${espacio.id} están incompletos.',
        );
      }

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
            'Los datos básicos del lugar ${lugar.id} no son válidos.',
          );
        }

        // Los servicios compartidos entre lugares pueden repetir ID,
        // pero dentro de un mismo lugar no debe haber duplicados.
        final identificadoresServicios = <String>{};
        for (final servicio in lugar.serviciosDisponibles) {
          if (servicio.id.trim().isEmpty ||
              !identificadoresServicios.add(servicio.id)) {
            throw StateError(
              'Hay un servicio vacío o duplicado en el lugar ${lugar.id}.',
            );
          }

          if (servicio.nombre.trim().isEmpty ||
              servicio.descripcion.trim().isEmpty ||
              servicio.precioCentimos < 0) {
            throw FormatException(
              'Los datos del servicio ${servicio.id} del lugar '
              '${lugar.id} no son válidos.',
            );
          }
        }

        if (lugar.actividades.any((actividad) => actividad.trim().isEmpty)) {
          throw FormatException(
            'El lugar ${lugar.id} contiene una actividad vacía.',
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
}
