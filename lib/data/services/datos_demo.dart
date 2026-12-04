import '../models/servicio_extra_dto.dart';
import '../models/servicio_contratado_dto.dart';
import '../models/comentario_dto.dart';
import '../models/disponibilidad_dia_dto.dart';
import '../models/franja_disponibilidad_dto.dart';
import '../models/contacto_local_dto.dart';
import '../models/espacio_dto.dart';
import '../models/lugar_dto.dart';
import '../models/reserva_dto.dart';
import '../models/usuario_dto.dart';

// ======================================================
// FECHA DE REFERENCIA
// ======================================================

final fechaReferenciaDemo = DateTime.now();

// ======================================================
// CONTACTO DE LA LIGA POKÉMON
// ======================================================

const contactoLiga = ContactoLocalDto(
  id: 'c1',
  nombre: 'Malva',
  telefono: '600 000 101',
  correo: 'malva@kalos.example',
);

// ======================================================
// SERVICIOS EXTRA
// ======================================================

// Efecto especial de la Cámara de la Marea.

const efectoAgua = ServicioExtraDto(
  id: 'efecto_agua',
  nombre: 'Efectos especiales de agua',
  descripcion:
      'Efectos de agua, chorros y ambientación acuática durante los combates.',
  precioCentimos: 2500,
);

// Efecto especial de la Cámara Ardiente.

const efectoFuego = ServicioExtraDto(
  id: 'efecto_fuego',
  nombre: 'Efectos especiales de fuego',
  descripcion:
      'Iluminación rojiza, efectos de llamas y ambientación térmica simulada.',
  precioCentimos: 2500,
);

// Efecto especial de la Cámara de la Forja.

const efectoAcero = ServicioExtraDto(
  id: 'efecto_acero',
  nombre: 'Efectos especiales de acero',
  descripcion:
      'Efectos de chispas, iluminación metálica y ambientación de forja.',
  precioCentimos: 3000,
);

// Efecto especial de la Cámara del Emblema Dragón.

const efectoDragon = ServicioExtraDto(
  id: 'efecto_dragon',
  nombre: 'Efectos especiales de dragón',
  descripcion:
      'Iluminación y efectos visuales inspirados en la energía dragón.',
  precioCentimos: 3000,
);

// Entrenamiento con un miembro del Alto Mando.
const entrenamientoAltoMandoMalva = ServicioExtraDto(
  id: 'entrenamiento_alto_mando_malva',
  nombre: 'Entrenamiento con Malva',
  descripcion: 'Sesión especial de entrenamiento dirigida por Malva alto mando del tipo fuego.',
  precioCentimos: 12000,
);
const entrenamientoAltoMandoWikstrom = ServicioExtraDto(
  id: 'entrenamiento_alto_mando_wikstrom',
  nombre: 'Entrenamiento con Wikstrom',
  descripcion: 'Sesión especial de entrenamiento dirigida por Wikstrom alto mando del tipo acero.',
  precioCentimos: 12000,
);
const entrenamientoAltoMandoSiebold = ServicioExtraDto(
  id: 'entrenamiento_alto_mando_siebold',
  nombre: 'Entrenamiento con Siebold',
  descripcion: 'Sesión especial de entrenamiento dirigida por Siebold alto mando del tipo agua.',
  precioCentimos: 12000,
);
const entrenamientoAltoMandoDrasna = ServicioExtraDto(
  id: 'entrenamiento_alto_mando_drasna',
  nombre: 'Entrenamiento con Drasna',
  descripcion: 'Sesión especial de entrenamiento dirigida por Drasna alto mando del tipo dragon.',
  precioCentimos: 12000,
);

// Entrenamiento con la campeona Diantha.

const entrenamientoCampeona = ServicioExtraDto(
  id: 'entrenamiento_campeona',
  nombre: 'Entrenamiento con la campeona',
  descripcion:
      'Sesión exclusiva de entrenamiento con Diantha, campeona de Kalos.',
  precioCentimos: 20000,
);

// ======================================================
// USUARIO DE DEMOSTRACIÓN
// ======================================================

const usuariosDemo = <UsuarioDto>[
  UsuarioDto(id: 'u1', nombre: 'Serena', correo: 'serena@kalos.example'),
];

// ======================================================
// LIGA POKÉMON Y SUS LUGARES
// ======================================================

const espaciosDemo = <EspacioDto>[
  EspacioDto(
    id: 'e1',
    nombre: 'Liga Pokémon de Kalos',
    descripcion:
        'Sede de la Liga Pokémon de Kalos. Sus cuatro cámaras permiten '
        'a los entrenadores participar en combates, entrenamientos y '
        'torneos frente a especialistas de la región.',
    ubicacion: 'Kalos · Palacio de la Liga Pokémon',
    horario: '09:00–20:00',
    condicionesUso:
        'Respetar las instalaciones, cuidar el material y seguir las '
        'indicaciones del personal de la Liga Pokémon.',
    imagenAsset: 'assets/images/LigaPokemonKalos.jpg',
    imagenesAssets: [
      'assets/images/Camara_de_agua.jpg',
      'assets/images/Camara_de_la_llama.jpg',
      'assets/images/Camara_del_acero.jpg',
      'assets/images/Camara_del_dragon.jpg',
    ],
    sitioWeb: null,
    contacto: contactoLiga,
    destacado: true,
    lugares: [
      // ------------------------------------------------
      // LUGAR 1: CÁMARA DE LA MAREA - AGUA
      // ------------------------------------------------

      LugarDto(
        id: 'l_liga_agua',
        nombre: 'Cámara de la Marea',
        descripcion:
            'Campo de combate de Siebold, especialista de tipo Agua. '
            'Una arena preparada para enfrentamientos y entrenamientos '
            'con Pokémon acuáticos.',
        aforo: 24,
        serviciosDisponibles: [
          efectoAgua,
          entrenamientoAltoMandoSiebold,
          entrenamientoCampeona,
        ],
        actividades: [
          'Combates Pokémon',
          'Entrenamiento Pokémon',
          'Torneos Pokémon',
        ],
        equipamiento: [
          'Campo de combate acuático',
          'Marcadores de combate',
          'Gradas para espectadores',
          'Zona de descanso',
        ],
        precioHoraCentimos: 5000,
        moneda: 'PKD',
      ),

      // ------------------------------------------------
      // LUGAR 2: CÁMARA ARDIENTE - FUEGO
      // ------------------------------------------------
      LugarDto(
        id: 'l_liga_fuego',
        nombre: 'Cámara Ardiente',
        descripcion:
            'Campo de combate de Malva, especialista de tipo Fuego. '
            'Una arena diseñada para entrenamientos y enfrentamientos '
            'con una ambientación volcánica.',
        aforo: 24,
        serviciosDisponibles: [
          efectoFuego,
          entrenamientoAltoMandoMalva,
          entrenamientoCampeona,
        ],
        actividades: [
          'Combates Pokémon',
          'Entrenamiento Pokémon',
          'Torneos Pokémon',
        ],
        equipamiento: [
          'Campo de combate',
          'Marcadores de combate',
          'Gradas para espectadores',
          'Zona de descanso',
        ],
        precioHoraCentimos: 5500,
        moneda: 'PKD',
      ),

      // ------------------------------------------------
      // LUGAR 3: CÁMARA DE LA FORJA - ACERO
      // ------------------------------------------------
      LugarDto(
        id: 'l_liga_acero',
        nombre: 'Cámara de la Forja',
        descripcion:
            'Campo de combate de Wikstrom, especialista de tipo Acero. '
            'Una arena con una estética medieval y una estructura '
            'inspirada en una gran fortaleza.',
        aforo: 24,
        serviciosDisponibles: [
          efectoAcero,
          entrenamientoAltoMandoWikstrom,
          entrenamientoCampeona,
        ],
        actividades: [
          'Combates Pokémon',
          'Entrenamiento Pokémon',
          'Torneos Pokémon',
        ],
        equipamiento: [
          'Campo de combate reforzado',
          'Marcadores de combate',
          'Gradas para espectadores',
          'Zona de descanso',
        ],
        precioHoraCentimos: 5200,
        moneda: 'PKD',
      ),

      // ------------------------------------------------
      // LUGAR 4: CÁMARA DEL EMBLEMA DRAGÓN - DRAGÓN
      // ------------------------------------------------
      LugarDto(
        id: 'l_liga_dragon',
        nombre: 'Cámara del Emblema Dragón',
        descripcion:
            'Campo de combate de Drasna, especialista de tipo Dragón. '
            'Una arena con una ambientación mística inspirada en los '
            'dragones de Kalos.',
        aforo: 24,
        serviciosDisponibles: [
          efectoDragon,
          entrenamientoAltoMandoDrasna,
          entrenamientoCampeona,
        ],
        actividades: [
          'Combates Pokémon',
          'Entrenamiento Pokémon',
          'Torneos Pokémon',
        ],
        equipamiento: [
          'Campo de combate',
          'Marcadores de combate',
          'Gradas para espectadores',
          'Zona de descanso',
        ],
        precioHoraCentimos: 6000,
        moneda: 'PKD',
      ),
    ],
  ),
];

// ======================================================
// RESERVAS DE DEMOSTRACIÓN
// ======================================================

// Creamos una reserva para mañana a las 10:00.
// Solo se reserva la Cámara de la Marea.

final reservasDemo = crearReservasDemo(fechaReferenciaDemo);

List<ReservaDto> crearReservasDemo(DateTime referencia) {
  final inicio = DateTime(
    referencia.year,
    referencia.month,
    referencia.day + 1,
    10,
  );

  final fin = inicio.add(const Duration(hours: 2));

  return List.unmodifiable([
    ReservaDto(
      id: 'r1',
      lugarId: 'l_liga_agua',
      usuarioId: 'u1',
      actividad: 'Combates Pokémon',
      inicioIso: inicio.toIso8601String(),
      finIso: fin.toIso8601String(),
      asistentes: 8,
      codigoEstado: 'CONF',
      serviciosContratados: [
        ServicioContratadoDto(
          servicioId: 'efecto_agua',
          nombre: 'Efectos especiales de agua',
          precioCentimos: 2500,
        ),
      ],
      tarifaHoraCentimos: 5000,
      precioTotalCentimos: 12500,
      moneda: 'PKD',
    ),
  ]);
}

// ======================================================
// COMENTARIOS DE LA LIGA POKÉMON
// ======================================================

// Los comentarios pertenecen al espacio completo,
// no a cada cámara de combate.

const comentariosDemo = <ComentarioDto>[
  ComentarioDto(
    id: 'co1',
    espacioId: 'e1',
    autorId: 'u1',
    puntuacion: 5,
    texto:
        'Una experiencia increíble. Los campos de combate están '
        'muy bien preparados y el ambiente de la Liga es espectacular.',
    fechaIso: '2026-10-20T18:00:00',
  ),
  ComentarioDto(
    id: 'co2',
    espacioId: 'e1',
    autorId: 'u1',
    puntuacion: 4,
    texto:
        'Me encantó entrenar en la Cámara de la Marea. '
        'Las instalaciones son excelentes para los combates Pokémon.',
    fechaIso: '2026-10-22T18:00:00',
  ),
];

// ======================================================
// DISPONIBILIDAD DE LOS LUGARES
// ======================================================

// Generamos siete días de disponibilidad para cada lugar.
// Las reservas activas son las únicas que bloquean horarios.

final disponibilidadDemo = crearDisponibilidadDemo(fechaReferenciaDemo);

List<DisponibilidadDiaDto> crearDisponibilidadDemo(DateTime referencia) {
  final resultado = <DisponibilidadDiaDto>[];

  // Cada jornada tiene tres franjas de dos horas.
  const horasInicio = [10, 13, 17];

  // Recorremos todos los espacios.
  for (final espacio in espaciosDemo) {
    // Recorremos las cámaras de combate del espacio.
    for (final lugar in espacio.lugares) {
      // Generamos hoy y los seis días siguientes.
      for (var diaIndex = 0; diaIndex < 7; diaIndex++) {
        final dia = DateTime(
          referencia.year,
          referencia.month,
          referencia.day + diaIndex,
        );

        final franjas = <FranjaDisponibilidadDto>[];

        // Generamos las franjas horarias del día.
        for (final hora in horasInicio) {
          final inicio = DateTime(dia.year, dia.month, dia.day, hora);

          final fin = inicio.add(const Duration(hours: 2));

          // Comprobamos si existe una reserva activa
          // que se solape con esta franja del mismo lugar.
          final reservada = reservasDemo.any((reserva) {
            if (reserva.lugarId != lugar.id || reserva.codigoEstado == 'CANC') {
              return false;
            }

            final inicioReserva = DateTime.parse(reserva.inicioIso);

            final finReserva = DateTime.parse(reserva.finIso);

            // Comprobamos si los intervalos se solapan.
            return inicio.isBefore(finReserva) && fin.isAfter(inicioReserva);
          });

          franjas.add(
            FranjaDisponibilidadDto(
              inicioIso: inicio.toIso8601String(),
              finIso: fin.toIso8601String(),
              disponible: !reservada,
            ),
          );
        }

        // Cada registro pertenece a una cámara concreta.
        resultado.add(
          DisponibilidadDiaDto(
            lugarId: lugar.id,
            fechaIso: dia.toIso8601String(),
            franjas: List.unmodifiable(franjas),
          ),
        );
      }
    }
  }

  return List.unmodifiable(resultado);
}
