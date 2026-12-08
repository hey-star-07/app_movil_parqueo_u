class AppConstants {
  AppConstants._();

  // Roles del sistema (4 roles)
  static const String roleAdminSistema = 'ADMIN_SISTEMA';
  static const String roleUser = 'USER';
  static const String roleAdminParqueo = 'ADMIN_PARQUEO';
  static const String roleSeguridad = 'SEGURIDAD';

  // Tipos / Cargos de usuario disponibles (UMSA)
  static const String tipoDocente = 'Docente';
  static const String tipoEstudiante = 'Estudiante';
  static const String tipoAdministrativo = 'Administrativo';
  static const String tipoAutoridad = 'Autoridad';
  static const String tipoDecano = 'Decano';
  static const String tipoJefe = 'Jefe';
  static const String tipoDirector = 'Director de Carrera';

  static const List<String> cargosDisponibles = [
    tipoEstudiante,
    tipoDocente,
    tipoAdministrativo,
    tipoAutoridad,
    tipoDecano,
    tipoJefe,
    tipoDirector,
  ];

  // Puerta por defecto (solo metadato interno si el backend lo requiere)
  static const String puertaJuanJosePerez = 'Juan José Pérez';
  static const String puertaFedericoSuazo = 'Federico Suazo';
  static const List<String> puertasIngreso = [
    puertaJuanJosePerez,
    puertaFedericoSuazo,
  ];

  // Tipos de vehículo
  static const Map<int, String> tiposVehiculo = {
    1: 'Automóvil',
    2: 'Motocicleta',
    3: 'Cuadratrax',
    4: 'Camioneta / Vagoneta',
    5: 'Camión',
  };

  // Estados generales
  static const String estadoActivo = 'ACTIVO';
  static const String estadoInactivo = 'INACTIVO';
  static const String estadoVigente = 'VIGENTE';
  static const String estadoVencida = 'VENCIDA';
  static const String estadoSuspendida = 'SUSPENDIDA';
  static const String estadoRetirada = 'RETIRADA';
  static const String estadoDentro = 'DENTRO';
  static const String estadoFuera = 'FUERA';
  static const String estadoRechazado = 'RECHAZADO';

  // Estados de denuncia y sanción
  static const String denunciaPendiente = 'PENDIENTE';
  static const String denunciaConDescargo = 'CON_DESCARGO';
  static const String denunciaResuelta = 'RESUELTA';

  static const String sancionActiva = 'ACTIVA';
  static const String sancionResuelta = 'RESUELTA';

  // Resultados de validación
  static const String resultadoAutorizado = 'AUTORIZADO';
  static const String resultadoNoAutorizado = 'NO_AUTORIZADO';

  // Códigos de área
  static const String areaA = 'A';
  static const String areaB = 'B';
  static const String areaC = 'C';
  static const String areaD = 'D';
  static const String areaSegundoPatio = 'SP';

  static const List<String> areasCodigos = ['A', 'B', 'C', 'D', 'SP'];

  static const int maxEsperaMinutos = 15;

  // Catálogo oficial de infracciones (a–i del Reglamento)
  static const List<Map<String, String>> catalogoInfracciones = [
    {
      'codigo': 'a',
      'titulo': 'Préstamo o roseta no visible',
      'detalle':
          'Dar en préstamo la roseta o no exhibirla en el parabrisas delantero.',
      'sancion': 'Informe técnico hasta retiro de roseta (DAF)',
    },
    {
      'codigo': 'b',
      'titulo': 'Conducta indecorosa o falta de respeto',
      'detalle':
          'Faltar al respeto a la institución, guardia de seguridad o usuarios.',
      'sancion': 'Proceso universitario según reglamento disciplinario',
    },
    {
      'codigo': 'c',
      'titulo': 'Múltiples movilidades con una roseta',
      'detalle':
          'Ingresar dos o más vehículos con una misma roseta o sin pegarla.',
      'sancion': 'Informe técnico / nuevo trámite obligatorio',
    },
    {
      'codigo': 'd',
      'titulo': 'Permanencia nocturna o en feriados',
      'detalle':
          'Dejar el vehículo estacionado de noche o en días feriados sin autorización.',
      'sancion': '1ra: amonestación escrita · Reincidencia: retiro inmediato',
    },
    {
      'codigo': 'e',
      'titulo': 'Estacionar fuera de espacio asignado',
      'detalle':
          'Parquear en curvas, banquetas, zonas de espera o cubriendo señalización.',
      'sancion': 'Denuncia / sanción administrativa',
    },
    {
      'codigo': 'f',
      'titulo': 'Doble fila o interrupción de circulación',
      'detalle':
          'Estacionar en doble fila u obstruir las vías de libre circulación.',
      'sancion': '1ra: llamado de atención · Reincidencia: suspensión del parqueo',
    },
    {
      'codigo': 'g',
      'titulo': 'Estacionar en área no autorizada',
      'detalle': 'Ocupar un área que no corresponde a la roseta asignada.',
      'sancion': 'Multa respectiva · Reincidencia: anulación del parqueo',
    },
    {
      'codigo': 'h',
      'titulo': 'Falsificación de roseta',
      'detalle': 'Uso o portación de roseta falsificada o adulterada.',
      'sancion': 'Informe técnico e instrumento de prueba para acciones legales',
    },
    {
      'codigo': 'i',
      'titulo': 'Ingreso/salida en fin de semana o feriado sin autorización',
      'detalle':
          'Circular fuera de horario en fines de semana/feriados sin permiso de Adm. Central.',
      'sancion': 'Prohibición de ingreso/salida e informe',
    },
  ];

  // Mensajes
  static const String msgSinConexion = 'Sin conexión a internet';
  static const String msgErrorGenerico = 'Ocurrió un error inesperado';
  static const String msgSesionExpirada =
      'Sesión expirada, inicie sesión nuevamente';
}
