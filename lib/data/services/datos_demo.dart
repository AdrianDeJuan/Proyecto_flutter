import '../models/servicio_extra_dto.dart';
import '../models/servicio_contratado_dto.dart';
import '../models/comentario_dto.dart';
import '../models/disponibilidad_dia_dto.dart';
import '../models/franja_disponibilidad_dto.dart';
import '../models/contacto_local_dto.dart';
import '../models/espacio_dto.dart';
import '../models/lugar_dto.dart';
import '../models/reserva_dto.dart';
import '../models/horario_reserva_dto.dart';
import '../models/usuario_dto.dart';

// ======================================================
// FECHA DE REFERENCIA
// ======================================================

final fechaReferenciaDemo = DateTime.now();

// ======================================================
// CONTACTOS
// ======================================================

const contactoLiga = ContactoLocalDto(
  id: 'c1',
  nombre: 'Malva',
  telefono: '600 000 101',
  correo: 'malva@kalos.example',
);

const contactoBastionBatalla = ContactoLocalDto(
  id: 'c2',
  nombre: 'Recepción del Bastión Batalla',
  telefono: '600 000 102',
  correo: 'bastion@kalos.example',
);

const contactoPalacioCenit = ContactoLocalDto(
  id: 'c3',
  nombre: 'Administración del Palacio Cénit',
  telefono: '600 000 103',
  correo: 'palacio@kalos.example',
);

const contactoTorreMaestra = ContactoLocalDto(
  id: 'c4',
  nombre: 'Recepción de la Torre Maestra',
  telefono: '600 000 104',
  correo: 'torremaestra@kalos.example',
);

const contactoTorrePrisma = ContactoLocalDto(
  id: 'c5',
  nombre: 'Información de la Torre Prisma',
  telefono: '600 000 105',
  correo: 'torreprisma@kalos.example',
);

const contactoHotelRicachilton = ContactoLocalDto(
  id: 'c6',
  nombre: 'Recepción del Gran Hotel Ricachilton',
  telefono: '600 000 106',
  correo: 'hotel@kalos.example',
);

// ======================================================
// SERVICIOS EXTRA
// ======================================================

// ------------------------------------------------------
// SERVICIOS DE LA LIGA POKÉMON
// ------------------------------------------------------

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
  descripcion: 'Sesión especial de entrenamiento dirigida por Malva, alto mando del tipo fuego.',
  precioCentimos: 12000,
);

const entrenamientoAltoMandoWikstrom = ServicioExtraDto(
  id: 'entrenamiento_alto_mando_wikstrom',
  nombre: 'Entrenamiento con Wikstrom',
  descripcion: 'Sesión especial de entrenamiento dirigida por Wikstrom, alto mando del tipo acero.',
  precioCentimos: 12000,
);

const entrenamientoAltoMandoSiebold = ServicioExtraDto(
  id: 'entrenamiento_alto_mando_siebold',
  nombre: 'Entrenamiento con Siebold',
  descripcion: 'Sesión especial de entrenamiento dirigida por Siebold, alto mando del tipo agua.',
  precioCentimos: 12000,
);

const entrenamientoAltoMandoDrasna = ServicioExtraDto(
  id: 'entrenamiento_alto_mando_drasna',
  nombre: 'Entrenamiento con Drasna',
  descripcion: 'Sesión especial de entrenamiento dirigida por Drasna, alto mando del tipo dragón.',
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

// ------------------------------------------------------
// SERVICIOS DE LOS NUEVOS ESPACIOS
// ------------------------------------------------------

// Bastión Batalla.

const arbitrajeTorneos = ServicioExtraDto(
  id: 'arbitraje_torneos',
  nombre: 'Arbitraje oficial',
  descripcion: 'Supervisión de combates y torneos por personal especializado.',
  precioCentimos: 4000,
);

// Palacio Cénit.

const montajePalacio = ServicioExtraDto(
  id: 'montaje_palacio',
  nombre: 'Montaje de eventos',
  descripcion:
      'Decoración y preparación de las instalaciones para eventos especiales.',
  precioCentimos: 6000,
);

// Torre Maestra.

const entrenamientoMega = ServicioExtraDto(
  id: 'entrenamiento_mega',
  nombre: 'Asesoramiento en Megaevolución',
  descripcion:
      'Sesión de orientación y entrenamiento especializado en Megaevolución.',
  precioCentimos: 10000,
);

// Torre Prisma.

const soporteTecnicoPrisma = ServicioExtraDto(
  id: 'soporte_tecnico_prisma',
  nombre: 'Soporte tecnológico',
  descripcion: 'Asistencia técnica y preparación de equipos para actividades y exhibiciones.',
  precioCentimos: 5000,
);

// Gran Hotel Ricachilton.

const cateringHotel = ServicioExtraDto(
  id: 'catering_hotel',
  nombre: 'Servicio de catering',
  descripcion: 'Servicio de comida y bebida para reuniones y celebraciones.',
  precioCentimos: 8000,
);

const decoracionHotel = ServicioExtraDto(
  id: 'decoracion_hotel',
  nombre: 'Decoración de eventos',
  descripcion: 'Decoración personalizada para celebraciones y acontecimientos especiales.',
  precioCentimos: 5000,
);

// ======================================================
// USUARIO DE DEMOSTRACIÓN
// ======================================================

const usuariosDemo = <UsuarioDto>[
  UsuarioDto(id: 'u1', nombre: 'Serena', correo: 'serena@kalos.example'),
];

// ======================================================
// ESPACIOS Y SUS LUGARES
// ======================================================

const espaciosDemo = <EspacioDto>[
  // ====================================================
  // ESPACIO 1: LIGA POKÉMON DE KALOS
  // ====================================================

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

  // ====================================================
  // ESPACIO 2: BASTIÓN BATALLA
  // ====================================================
  EspacioDto(
    id: 'e2',
    nombre: 'Bastión Batalla',
    descripcion:
        'Una prestigiosa instalación de Kalos dedicada a la '
        'organización de combates, torneos y competiciones Pokémon. '
        'Sus instalaciones permiten reunir a entrenadores '
        'de toda la región.',
    ubicacion: 'Kalos · Ruta 7',
    horario: '09:00–21:00',
    condicionesUso:
        'Respetar las normas de competición, cuidar el equipamiento '
        'y seguir las indicaciones del personal organizador.',
    imagenAsset: 'assets/images/Bastion batalla.jpg',
    imagenesAssets: [
      'assets/images/Arena de combate bastion batalla.jpg',
      'assets/images/Patio de entrenamiento bastion batalla.jpg',
    ],
    sitioWeb: null,
    contacto: contactoBastionBatalla,
    destacado: false,
    lugares: [
      LugarDto(
        id: 'l_bastion_arena',
        nombre: 'Arena de Combate',
        descripcion:
            'Gran campo de combate preparado para enfrentamientos '
            'individuales, dobles y torneos Pokémon.',
        aforo: 32,
        serviciosDisponibles: [arbitrajeTorneos],
        actividades: [
          'Combates Pokémon',
          'Torneos Pokémon',
          'Competiciones individuales y dobles',
        ],
        equipamiento: [
          'Campo de combate',
          'Marcadores de puntuación',
          'Gradas para espectadores',
          'Sistema de megafonía',
        ],
        precioHoraCentimos: 7500,
        moneda: 'PKD',
      ),
      LugarDto(
        id: 'l_bastion_patio',
        nombre: 'Patio de Entrenamiento',
        descripcion:
            'Espacio abierto destinado a entrenamientos, '
            'prácticas de combate y preparación de equipos Pokémon.',
        aforo: 18,
        serviciosDisponibles: [arbitrajeTorneos],
        actividades: [
          'Entrenamiento Pokémon',
          'Prácticas de combate',
          'Preparación de equipos',
        ],
        equipamiento: [
          'Zonas de entrenamiento',
          'Material de práctica',
          'Marcadores',
          'Zona de descanso',
        ],
        precioHoraCentimos: 5000,
        moneda: 'PKD',
      ),
    ],
  ),

  // ====================================================
  // ESPACIO 3: PALACIO CÉNIT
  // ====================================================
  EspacioDto(
    id: 'e3',
    nombre: 'Palacio Cénit',
    descripcion:
        'Majestuoso palacio de Kalos rodeado de jardines y '
        'amplios espacios históricos. Sus instalaciones son '
        'ideales para celebraciones, recepciones y eventos especiales.',
    ubicacion: 'Kalos · Ruta 6',
    horario: '09:00–22:00',
    condicionesUso:
        'Respetar el carácter histórico del palacio, mantener '
        'las instalaciones en buen estado y seguir las indicaciones '
        'del personal.',
    imagenAsset: 'assets/images/Palacio cenit.jpg',
    imagenesAssets: [
      'assets/images/Gran salon palacio cenit.jpg',
      'assets/images/Palacio Zenit jardines del palacio.jpg',
    ],
    sitioWeb: null,
    contacto: contactoPalacioCenit,
    destacado: false,
    lugares: [
      LugarDto(
        id: 'l_palacio_salon',
        nombre: 'Gran Salón',
        descripcion:
            'Elegante salón interior destinado a recepciones, '
            'celebraciones y acontecimientos sociales.',
        aforo: 60,
        serviciosDisponibles: [montajePalacio],
        actividades: [
          'Celebraciones',
          'Recepciones oficiales',
          'Eventos sociales',
        ],
        equipamiento: [
          'Mesas y sillas',
          'Escenario',
          'Iluminación ambiental',
          'Sistema de sonido',
        ],
        precioHoraCentimos: 10000,
        moneda: 'PKD',
      ),
      LugarDto(
        id: 'l_palacio_jardines',
        nombre: 'Jardines del Palacio',
        descripcion:
            'Espacio exterior rodeado de vegetación y fuentes, '
            'perfecto para eventos al aire libre.',
        aforo: 40,
        serviciosDisponibles: [montajePalacio],
        actividades: ['Eventos al aire libre', 'Exposiciones', 'Celebraciones'],
        equipamiento: [
          'Zonas ajardinadas',
          'Fuentes ornamentales',
          'Iluminación exterior',
          'Zona de recepción',
        ],
        precioHoraCentimos: 7000,
        moneda: 'PKD',
      ),
    ],
  ),

  // ====================================================
  // ESPACIO 4: TORRE MAESTRA
  // ====================================================
  EspacioDto(
    id: 'e4',
    nombre: 'Torre Maestra',
    descripcion:
        'Emblemática torre de Ciudad Yantra, conocida por su '
        'relación con la Megaevolución. Sus instalaciones están '
        'dedicadas al aprendizaje y entrenamiento avanzado de Pokémon.',
    ubicacion: 'Kalos · Ciudad Yantra',
    horario: '09:00–20:00',
    condicionesUso:
        'Seguir las normas de seguridad durante los entrenamientos '
        'y utilizar correctamente el equipamiento de las instalaciones.',
    imagenAsset: 'assets/images/Torre maestra.jpg',
    imagenesAssets: [
      'assets/images/Torre maestra sala de entrenamiento.jpg',
      'assets/images/Torre maestra plataforma de la megaevolucion.jpg',
    ],
    sitioWeb: null,
    contacto: contactoTorreMaestra,
    destacado: false,
    lugares: [
      LugarDto(
        id: 'l_maestra_entrenamiento',
        nombre: 'Sala de Entrenamiento',
        descripcion:
            'Sala preparada para sesiones de entrenamiento avanzado '
            'y aprendizaje de técnicas especiales.',
        aforo: 20,
        serviciosDisponibles: [entrenamientoMega],
        actividades: [
          'Entrenamiento Pokémon',
          'Preparación para combates',
          'Aprendizaje de técnicas especiales',
        ],
        equipamiento: [
          'Zona de entrenamiento',
          'Material de práctica',
          'Paneles informativos',
          'Zona de descanso',
        ],
        precioHoraCentimos: 8500,
        moneda: 'PKD',
      ),
      LugarDto(
        id: 'l_maestra_megaevolucion',
        nombre: 'Plataforma de Megaevolución',
        descripcion:
            'Espacio especializado para demostraciones y prácticas '
            'relacionadas con la energía de la Megaevolución.',
        aforo: 12,
        serviciosDisponibles: [entrenamientoMega],
        actividades: [
          'Prácticas de Megaevolución',
          'Demostraciones Pokémon',
          'Entrenamiento avanzado',
        ],
        equipamiento: [
          'Plataforma de combate',
          'Dispositivos de medición energética',
          'Pantallas informativas',
          'Sistema de seguridad',
        ],
        precioHoraCentimos: 12000,
        moneda: 'PKD',
      ),
    ],
  ),

  // ====================================================
  // ESPACIO 5: TORRE PRISMA
  // ====================================================
  EspacioDto(
    id: 'e5',
    nombre: 'Torre Prisma',
    descripcion:
        'La emblemática torre de Ciudad Luminalia, símbolo de '
        'la ciudad y referente de innovación tecnológica. '
        'Sus espacios están preparados para actividades, '
        'exhibiciones y combates Pokémon.',
    ubicacion: 'Kalos · Ciudad Luminalia',
    horario: '09:00–21:00',
    condicionesUso:
        'Respetar las instalaciones tecnológicas, seguir las '
        'indicaciones del personal y utilizar correctamente '
        'los equipos disponibles.',
    imagenAsset: 'assets/images/Torre ciudad iluminalia.jpg',
    imagenesAssets: [
      'assets/images/Torre prisma arena de combate.jpg',
      'assets/images/Torre prisma sala de exhibiciones.jpg',
    ],
    sitioWeb: null,
    contacto: contactoTorrePrisma,
    destacado: false,
    lugares: [
      LugarDto(
        id: 'l_prisma_arena',
        nombre: 'Arena Prisma',
        descripcion:
            'Espacio de combate equipado con sistemas tecnológicos '
            'para organizar enfrentamientos y actividades Pokémon.',
        aforo: 24,
        serviciosDisponibles: [soporteTecnicoPrisma],
        actividades: [
          'Combates Pokémon',
          'Entrenamiento Pokémon',
          'Exhibiciones tecnológicas',
        ],
        equipamiento: [
          'Campo de combate',
          'Pantallas digitales',
          'Marcadores electrónicos',
          'Sistema de iluminación',
        ],
        precioHoraCentimos: 9000,
        moneda: 'PKD',
      ),
      LugarDto(
        id: 'l_prisma_exhibiciones',
        nombre: 'Sala de Exhibiciones',
        descripcion:
            'Sala preparada para presentaciones, demostraciones '
            'tecnológicas y exhibiciones relacionadas con el mundo Pokémon.',
        aforo: 35,
        serviciosDisponibles: [soporteTecnicoPrisma],
        actividades: [
          'Exposiciones',
          'Presentaciones',
          'Demostraciones tecnológicas',
        ],
        equipamiento: [
          'Proyectores',
          'Pantallas digitales',
          'Sistema de sonido',
          'Iluminación ambiental',
        ],
        precioHoraCentimos: 7500,
        moneda: 'PKD',
      ),
    ],
  ),

  // ====================================================
  // ESPACIO 6: GRAN HOTEL RICACHILTON
  // ====================================================
  EspacioDto(
    id: 'e6',
    nombre: 'Gran Hotel Ricachilton',
    descripcion:
        'Prestigioso hotel de Ciudad Luminalia conocido por '
        'sus instalaciones exclusivas y su atención distinguida. '
        'Ofrece espacios para reuniones, celebraciones y eventos '
        'de alto nivel.',
    ubicacion: 'Kalos · Ciudad Luminalia',
    horario: '08:00–23:00',
    condicionesUso:
        'Mantener el orden, respetar las instalaciones y cumplir '
        'las normas de organización de eventos del hotel.',
    imagenAsset: 'assets/images/Gran hotel ricachilton.png',
    imagenesAssets: [
      'assets/images/Gran hotel ricachilton salon de banquetes.jpg',
      'assets/images/Gran hotel ricachilton sala de reuniones.jpg',
    ],
    sitioWeb: null,
    contacto: contactoHotelRicachilton,
    destacado: false,
    lugares: [
      LugarDto(
        id: 'l_hotel_banquetes',
        nombre: 'Salón de Banquetes',
        descripcion:
            'Amplio salón elegante para organizar celebraciones, '
            'banquetes y reuniones de carácter especial.',
        aforo: 80,
        serviciosDisponibles: [cateringHotel, decoracionHotel],
        actividades: ['Celebraciones', 'Banquetes', 'Eventos sociales'],
        equipamiento: [
          'Mesas y sillas',
          'Escenario',
          'Iluminación decorativa',
          'Sistema de sonido',
        ],
        precioHoraCentimos: 11000,
        moneda: 'PKD',
      ),
      LugarDto(
        id: 'l_hotel_reuniones',
        nombre: 'Sala de Reuniones',
        descripcion:
            'Sala privada y confortable destinada a reuniones, '
            'encuentros profesionales y planificación de eventos.',
        aforo: 20,
        serviciosDisponibles: [cateringHotel],
        actividades: [
          'Reuniones',
          'Encuentros profesionales',
          'Planificación de eventos',
        ],
        equipamiento: [
          'Mesa de reuniones',
          'Sillas',
          'Pantalla de presentación',
          'Conexión audiovisual',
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

// Creamos dos reservas de demostración:
// - Una reserva confirmada en la Liga Pokémon.
// - Una reserva pendiente en el Bastión Batalla.

final reservasDemo = crearReservasDemo(fechaReferenciaDemo);

List<ReservaDto> crearReservasDemo(DateTime referencia) {
  // ----------------------------------------------------
  // RESERVA 1: LIGA POKÉMON
  // Mañana a las 10:00.
  // ----------------------------------------------------

  final inicio = DateTime(
    referencia.year,
    referencia.month,
    referencia.day + 1,
    10,
  );

  final fin = inicio.add(const Duration(hours: 2));

  // ----------------------------------------------------
  // RESERVA 2: BASTIÓN BATALLA
  // Dentro de dos días a las 13:00.
  // ----------------------------------------------------

  final inicioBastion = DateTime(
    referencia.year,
    referencia.month,
    referencia.day + 2,
    13,
  );

  final finBastion = inicioBastion.add(const Duration(hours: 2));

  return List.unmodifiable([
    // --------------------------------------------------
    // RESERVA 1: CÁMARA DE LA MAREA
    // --------------------------------------------------

    ReservaDto(
      id: 'r1',
      lugarId: 'l_liga_agua',
      usuarioId: 'u1',
      actividad: 'Combates Pokémon',
      horarios: [
        HorarioReservaDto(
          inicioIso: inicio.toIso8601String(),
          finIso: fin.toIso8601String(),
        ),
      ],
      asistentes: 8,
      codigoEstado: 'CONF',
      serviciosContratados: [
        const ServicioContratadoDto(
          servicioId: 'efecto_agua',
          nombre: 'Efectos especiales de agua',
          precioCentimos: 2500,
        ),
      ],
      tarifaHoraCentimos: 5000,
      precioTotalCentimos: 12500,
      moneda: 'PKD',
    ),

    // --------------------------------------------------
    // RESERVA 2: ARENA DE COMBATE DEL BASTIÓN
    // --------------------------------------------------
    ReservaDto(
      id: 'r2',
      lugarId: 'l_bastion_arena',
      usuarioId: 'u1',
      actividad: 'Torneos Pokémon',
      horarios: [
        HorarioReservaDto(
          inicioIso: inicioBastion.toIso8601String(),
          finIso: finBastion.toIso8601String(),
        ),
      ],
      asistentes: 12,
      codigoEstado: 'PEND',
      serviciosContratados: [
        const ServicioContratadoDto(
          servicioId: 'arbitraje_torneos',
          nombre: 'Arbitraje oficial',
          precioCentimos: 4000,
        ),
      ],
      tarifaHoraCentimos: 7500,
      precioTotalCentimos: 19000,
      moneda: 'PKD',
    ),
  ]);
}

// ======================================================
// COMENTARIOS DE LOS ESPACIOS
// ======================================================

// Los comentarios pertenecen al espacio completo,
// no a cada lugar reservable.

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
    // Recorremos los lugares del espacio.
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

            // Una misma reserva puede ocupar varios intervalos.
            return reserva.horarios.any((horario) {
              final inicioReserva = DateTime.parse(horario.inicioIso);
              final finReserva = DateTime.parse(horario.finIso);

              return inicio.isBefore(finReserva) && fin.isAfter(inicioReserva);
            });
          });

          franjas.add(
            FranjaDisponibilidadDto(
              inicioIso: inicio.toIso8601String(),
              finIso: fin.toIso8601String(),
              disponible: !reservada,
            ),
          );
        }

        // Cada registro pertenece a un lugar concreto.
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
