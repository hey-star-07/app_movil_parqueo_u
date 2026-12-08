import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/entry_exit_repository.dart';
import 'visitor_state.dart';

class VisitorCubit extends Cubit<VisitorState> {
  final EntryExitRepository repository;
  VisitorCubit(this.repository) : super(VisitorInitial());

  Future<void> register({
    required String nombre,
    required String ci,
    required String licencia,
    required int numPersonas,
    required String motivo,
    required String oficinaVisita,
    required String placa,
    required int areaId,
    required DateTime fechaHoraEntrada,
    required int registradoPor,
    int? duracionHoras,
  }) async {
    emit(VisitorLoading());
    try {
      final res = await repository.registerVisitor(
        nombre: nombre,
        ci: ci,
        licencia: licencia,
        numPersonas: numPersonas,
        motivo: motivo,
        oficinaVisita: oficinaVisita,
        placa: placa,
        areaId: areaId,
        fechaHoraEntrada: fechaHoraEntrada,
        registradoPor: registradoPor,
        duracionHoras: duracionHoras,
      );
      if (res['Resultado'] == 'AUTORIZADO') {
        emit(VisitorRegistered(
          res['VisitanteID'] ?? 0,
          res['IngresoID'] ?? 0,
        ));
      } else {
        emit(VisitorError(res['Motivo'] ?? 'No se pudo registrar'));
      }
    } catch (e) {
      emit(VisitorError(_mapError(e)));
    }
  }

  void reset() => emit(VisitorInitial());

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return 'Error: $msg';
  }
}
