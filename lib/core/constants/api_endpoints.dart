import '../config/app_config.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static String get _base => AppConfig.apiBaseUrl;

  static String get login => '$_base/auth/login';
  static String get logout => '$_base/auth/logout';
  static String get me => '$_base/auth/me';

  static String get whitelist => '$_base/whitelist';
  static String whitelistById(int id) => '$_base/whitelist/$id';

  static String get users => '$_base/users';
  static String userById(int id) => '$_base/users/$id';

  static String get vehicles => '$_base/vehicles';
  static String vehicleByPlate(String placa) => '$_base/vehicles/placa/$placa';
  static String vehicleById(int id) => '$_base/vehicles/$id';
  static String vehiclePhoto(int id) => '$_base/vehicles/$id/foto';

  static String get rosetas => '$_base/rosetas';
  static String get myRoseta => '$_base/rosetas/mia';
  static String validateRosetaByPlate(String placa) =>
      '$_base/rosetas/validar/$placa';

  static String get areas => '$_base/areas';
  static String get areasAvailability => '$_base/areas/disponibilidad';
  static String areaAforo(int id) => '$_base/areas/$id/aforo';

  static String get validatePlate => '$_base/entry-exit/validar';
  static String get registerEntry => '$_base/entry-exit/ingreso';
  static String get registerExit => '$_base/entry-exit/salida';
  static String get registerVisitor => '$_base/entry-exit/visitante';
  static String get vehiclesInside => '$_base/entry-exit/dentro';
  static String get registerIncident => '$_base/entry-exit/incidencia';

  static String get denuncias => '$_base/denuncias';
  static String get myDenuncias => '$_base/denuncias/mias';
  static String get tiposInfraccion => '$_base/denuncias/tipos';
  static String denunciaDescargo(int id) => '$_base/denuncias/$id/descargo';

  static String get sanciones => '$_base/sanciones';
  static String get mySanciones => '$_base/sanciones/mias';
  static String resolveSancion(int id) => '$_base/sanciones/$id/resolver';

  static String get notifications => '$_base/notifications';
  static String markNotificationRead(int id) =>
      '$_base/notifications/$id/leer';

  static String get myHistory => '$_base/history/mia';
  static String get reports => '$_base/reports/resumen';
}
