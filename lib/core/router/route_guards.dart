import '../constants/app_constants.dart';
import '../../features/auth/models/user.dart';

class RouteGuards {
  RouteGuards._();

  static bool hasRole(User? user, List<String> roles) {
    if (user == null) return false;
    return roles.contains(user.rol);
  }

  static String homeForRole(User? user) {
    if (user == null) return '/login';
    switch (user.rol) {
      case AppConstants.roleAdminSistema:
        return '/admin/home';
      case AppConstants.roleAdminParqueo:
        return '/parqueo/home';
      case AppConstants.roleSeguridad:
        return '/seguridad/home';
      case AppConstants.roleUser:
      default:
        return '/user/home';
    }
  }
}