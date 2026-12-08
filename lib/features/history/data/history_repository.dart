import '../models/history_entry.dart';
import 'history_api.dart';

class HistoryRepository {
  final HistoryApi api;
  HistoryRepository(this.api);

  Future<List<HistoryEntry>> myHistory() async {
    final list = await api.myHistory();
    return list.map(HistoryEntry.fromJson).toList();
  }

  Future<List<HistoryEntry>> userHistory(int usuarioId) async {
    final list = await api.userHistory(usuarioId);
    return list.map(HistoryEntry.fromJson).toList();
  }
}