import '../models/sancion.dart';
import 'sanciones_api.dart';

class SancionesRepository {
  final SancionesApi api;
  SancionesRepository(this.api);

  Future<List<Sancion>> getMine() async {
    final list = await api.getMine();
    return list.map(Sancion.fromJson).toList();
  }

  Future<List<Sancion>> getAll() async {
    final list = await api.getAll();
    return list.map(Sancion.fromJson).toList();
  }

  Future<void> resolve(int id, {String? observacion}) =>
      api.resolve(id, observacion: observacion);
}