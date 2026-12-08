import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/entry_exit_repository.dart';
import '../models/validation_result.dart';
import 'entry_state.dart';

class EntryCubit extends Cubit<EntryState> {
  final EntryExitRepository repository;
  ValidationResult? _lastValidation;

  EntryCubit(this.repository) : super(EntryInitial());

  ValidationResult? get lastValidation => _lastValidation;

  Future<void> validatePlate(String placa) async {
    emit(EntryLoading());
    try {
      final v = await repository.validatePlate(placa);
      _lastValidation = v;
      emit(EntryValidated(v));
    } catch (e) {
      emit(EntryError(_mapError(e)));
    }
  }

  Future<void> registerEntry({
    required String placa,
    required int areaId,
    required String conductor,
    required String licencia,
    required int numPersonas,
    required DateTime fechaHoraEntrada,
    required int registradoPor,
    int? visitanteId,
  }) async {
    emit(EntryLoading());
    try {
      final res = await repository.registerEntry(
        placa: placa,
        areaId: areaId,
        conductor: conductor,
        licencia: licencia,
        numPersonas: numPersonas,
        fechaHoraEntrada: fechaHoraEntrada,
        registradoPor: registradoPor,
        visitanteId: visitanteId,
      );
      final resultado = res['Resultado'];
      if (resultado == 'AUTORIZADO') {
        emit(EntryRegistered(res['IngresoID'] ?? 0, placa));
      } else {
        emit(EntryError(res['Motivo'] ?? 'Ingreso rechazado'));
      }
    } catch (e) {
      emit(EntryError(_mapError(e)));
    }
  }

  Future<void> reportIncident({
    required String placa,
    required String tipoIrregularidad,
    required String detalle,
    required int reportadoPor,
  }) async {
    await repository.reportIncident(
      placa: placa,
      tipoIrregularidad: tipoIrregularidad,
      detalle: detalle,
      reportadoPor: reportadoPor,
    );
  }

  void reset() {
    _lastValidation = null;
    emit(EntryInitial());
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return 'Error: $msg';
  }
}
