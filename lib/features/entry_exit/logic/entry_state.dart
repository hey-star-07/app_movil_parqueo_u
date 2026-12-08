import 'package:equatable/equatable.dart';
import '../models/validation_result.dart';

abstract class EntryState extends Equatable {
  const EntryState();
  @override
  List<Object?> get props => [];
}

class EntryInitial extends EntryState {}
class EntryLoading extends EntryState {}

class EntryValidated extends EntryState {
  final ValidationResult validation;
  const EntryValidated(this.validation);
  @override
  List<Object?> get props => [validation];
}

class EntryRegistered extends EntryState {
  final int ingresoId;
  final String placa;
  const EntryRegistered(this.ingresoId, this.placa);
  @override
  List<Object?> get props => [ingresoId, placa];
}

class EntryError extends EntryState {
  final String message;
  const EntryError(this.message);
  @override
  List<Object?> get props => [message];
}