import 'package:equatable/equatable.dart';
import '../models/denuncia.dart';
import '../models/tipo_infraccion.dart';

abstract class DenunciasState extends Equatable {
  const DenunciasState();
  @override
  List<Object?> get props => [];
}

class DenunciasInitial extends DenunciasState {}
class DenunciasLoading extends DenunciasState {}

class DenunciasLoaded extends DenunciasState {
  final List<Denuncia> denuncias;
  const DenunciasLoaded(this.denuncias);
  @override
  List<Object?> get props => [denuncias];
}

class TiposInfraccionLoaded extends DenunciasState {
  final List<TipoInfraccion> tipos;
  const TiposInfraccionLoaded(this.tipos);
  @override
  List<Object?> get props => [tipos];
}

class DenunciaCreated extends DenunciasState {
  final int denunciaId;
  const DenunciaCreated(this.denunciaId);
  @override
  List<Object?> get props => [denunciaId];
}

class DenunciasError extends DenunciasState {
  final String message;
  const DenunciasError(this.message);
  @override
  List<Object?> get props => [message];
}