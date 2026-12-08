import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/areas_repository.dart';
import 'areas_state.dart';

class AreasCubit extends Cubit<AreasState> {
  final AreasRepository repository;
  Timer? _timer;
  AreasCubit(this.repository) : super(AreasInitial());

  Future<void> load() async {
    try {
      if (state is! AreasLoaded) emit(AreasLoading());
      final list = await repository.availability();
      emit(AreasLoaded(list));
    } catch (e) {
      emit(AreasError(_mapError(e)));
    }
  }

  Future<bool> updateAforo(int areaId, int aforoMaximo) async {
    try {
      await repository.updateAforo(areaId, aforoMaximo);
      await load();
      return true;
    } catch (e) {
      emit(AreasError(_mapError(e)));
      return false;
    }
  }

  /// Carga inicial + refresco automático cada 15 segundos.
  void startAutoRefresh({Duration interval = const Duration(seconds: 15)}) {
    _timer?.cancel();
    load();
    _timer = Timer.periodic(interval, (_) => load());
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return 'Error: $msg';
  }
}
