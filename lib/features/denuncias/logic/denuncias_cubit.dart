import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/denuncias_repository.dart';
import '../models/tipo_infraccion.dart';
import 'denuncias_state.dart';

class DenunciasCubit extends Cubit<DenunciasState> {
  final DenunciasRepository repository;
  List<TipoInfraccion> _tipos = TipoInfraccion.catalogoOficial;

  DenunciasCubit(this.repository) : super(DenunciasInitial());

  List<TipoInfraccion> get tipos => _tipos;

  Future<void> load({
    bool onlyMine = false,
    int? usuarioId,
    List<String> placas = const [],
  }) async {
    emit(DenunciasLoading());
    try {
      _tipos = await repository.getTipos();
      final list = onlyMine
          ? await repository.getMine(usuarioId: usuarioId, placas: placas)
          : await repository.getAll();
      emit(DenunciasLoaded(list, tipos: _tipos));
    } catch (e) {
      emit(DenunciasError(_mapError(e)));
    }
  }

  Future<void> loadTipos() async {
    _tipos = await repository.getTipos();
  }

  Future<void> create({
    required String placa,
    required int tipoInfraccionId,
    required String codigoInfraccion,
    required String descripcion,
    required int reportadoPor,
    String? fotoUrl,
    String? ubicacion,
  }) async {
    emit(DenunciasLoading());
    try {
      final id = await repository.create(
        placa: placa,
        tipoInfraccionId: tipoInfraccionId,
        codigoInfraccion: codigoInfraccion,
        descripcion: descripcion,
        reportadoPor: reportadoPor,
        fotoUrl: fotoUrl,
        ubicacion: ubicacion,
      );
      emit(DenunciaCreated(id));
    } catch (e) {
      emit(DenunciasError(_mapError(e)));
    }
  }

  Future<bool> submitDescargo({
    required int denunciaId,
    required String descargo,
    bool onlyMine = true,
    int? usuarioId,
    List<String> placas = const [],
  }) async {
    try {
      await repository.submitDescargo(denunciaId, descargo);
      await load(onlyMine: onlyMine, usuarioId: usuarioId, placas: placas);
      return true;
    } catch (e) {
      emit(DenunciasError(_mapError(e)));
      return false;
    }
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return msg.replaceFirst('Exception: ', '');
  }
}
