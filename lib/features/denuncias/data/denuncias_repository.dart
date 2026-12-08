import '../models/denuncia.dart';
import '../models/tipo_infraccion.dart';
import 'denuncias_api.dart';

class DenunciasRepository {
  final DenunciasApi api;
  DenunciasRepository(this.api);

  Future<List<Denuncia>> getMine() async {
    final list = await api.getMine();
    return list.map(Denuncia.fromJson).toList();
  }

  Future<List<Denuncia>> getAll() async {
    final list = await api.getAll();
    return list.map(Denuncia.fromJson).toList();
  }

  Future<List<TipoInfraccion>> getTipos() async {
    final list = await api.getTipos();
    return list.map(TipoInfraccion.fromJson).toList();
  }

  Future<int> create({
    required int tipoInfraccionId,
    required String descripcion,
    int? vehiculoId,
    double? latitud,
    double? longitud,
    bool esTransferencia = false,
  }) {
    return api.create({
      'tipoInfraccionId': tipoInfraccionId,
      'descripcion': descripcion,
      'vehiculoId': vehiculoId,
      'latitud': latitud,
      'longitud': longitud,
      'esTransferencia': esTransferencia,
    });
  }
}