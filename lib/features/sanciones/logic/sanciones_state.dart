import 'package:equatable/equatable.dart';
import '../models/sancion.dart';

abstract class SancionesState extends Equatable {
  const SancionesState();
  @override
  List<Object?> get props => [];
}

class SancionesInitial extends SancionesState {}
class SancionesLoading extends SancionesState {}

class SancionesLoaded extends SancionesState {
  final List<Sancion> sanciones;
  const SancionesLoaded(this.sanciones);
  @override
  List<Object?> get props => [sanciones];
}

class SancionResolved extends SancionesState {
  final int sancionId;
  const SancionResolved(this.sancionId);
  @override
  List<Object?> get props => [sancionId];
}

class SancionesError extends SancionesState {
  final String message;
  const SancionesError(this.message);
  @override
  List<Object?> get props => [message];
}