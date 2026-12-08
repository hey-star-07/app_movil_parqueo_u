import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/entry_exit_repository.dart';
import 'inside_state.dart';

class InsideCubit extends Cubit<InsideState> {
  final EntryExitRepository repository;
  Timer? _timer;
  InsideCubit(this.repository) : super(InsideInitial());

  Future<void> load() async {
    try {
      if (state is! InsideLoaded) emit(InsideLoading());
      final list = await repository.vehiclesInside();
      emit(InsideLoaded(list));
    } catch (e) {
      emit(InsideError(_mapError(e)));
    }
  }

  void startAutoRefresh({Duration interval = const Duration(seconds: 20)}) {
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