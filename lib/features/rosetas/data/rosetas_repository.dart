import '../models/roseta.dart';
import '../models/roseta_validation.dart';
import 'rosetas_api.dart';

class RosetasRepository {
  final RosetasApi api;
  RosetasRepository(this.api);

  Future<List<Roseta>> getMine() async {
    final list = await api.getMine();
    return list.map(Roseta.fromJson).toList();
  }

  Future<RosetaValidation> validateByPlate(String placa) async {
    final json = await api.validateByPlate(placa.trim().toUpperCase());
    return RosetaValidation.fromJson(json);
  }
}