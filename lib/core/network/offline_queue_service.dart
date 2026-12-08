import 'dart:convert';

import '../constants/storage_keys.dart';
import '../network/network_info.dart';
import '../storage/local_storage.dart';

class OfflineOperation {
  final String id;
  final String type; // 'ENTRY', 'EXIT', 'VISITOR', 'INCIDENT'
  final String puerta;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  OfflineOperation({
    required this.id,
    required this.type,
    required this.puerta,
    required this.payload,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'puerta': puerta,
        'payload': payload,
        'createdAt': createdAt.toIso8601String(),
      };

  factory OfflineOperation.fromJson(Map<String, dynamic> json) {
    return OfflineOperation(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'ENTRY',
      puerta: json['puerta']?.toString() ?? 'Juan José Pérez',
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}

/// Servicio de cola offline para las puertas Juan José Pérez y Federico Suazo.
class OfflineQueueService {
  final LocalStorage _storage;
  final NetworkInfo _networkInfo;

  OfflineQueueService(this._storage, this._networkInfo);

  Future<bool> get isOnline => _networkInfo.isConnected;

  Future<String> getActiveGate() async {
    final gate = await _storage.getString(StorageKeys.activeGate);
    return (gate != null && gate.isNotEmpty) ? gate : 'Juan José Pérez';
  }

  Future<void> setActiveGate(String puerta) async {
    await _storage.setString(StorageKeys.activeGate, puerta);
  }

  Future<List<OfflineOperation>> getPending() async {
    final raw = await _storage.getString(StorageKeys.offlineQueue);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => OfflineOperation.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> enqueue({
    required String type,
    required String puerta,
    required Map<String, dynamic> payload,
  }) async {
    final current = await getPending();
    final op = OfflineOperation(
      id: '${DateTime.now().millisecondsSinceEpoch}_${current.length}',
      type: type,
      puerta: puerta,
      payload: payload,
      createdAt: DateTime.now(),
    );
    current.add(op);
    await _save(current);
  }

  Future<void> removeById(String id) async {
    final current = await getPending();
    current.removeWhere((e) => e.id == id);
    await _save(current);
  }

  Future<void> clear() async {
    await _storage.remove(StorageKeys.offlineQueue);
  }

  Future<void> _save(List<OfflineOperation> items) async {
    await _storage.setString(
      StorageKeys.offlineQueue,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }
}
