import '../models/area.dart';
import 'areas_api.dart';

class AreasRepository {
  final AreasApi api;
  AreasRepository(this.api);

  Future<List<Area>> availability() async {
    final list = await api.availability();
    return list.map(Area.fromJson).toList();
  }

  Future<void> updateAforo(int areaId, int aforoMaximo) =>
      api.updateAforo(areaId, aforoMaximo);
}
