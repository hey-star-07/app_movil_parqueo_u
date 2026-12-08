import 'package:equatable/equatable.dart';
import '../models/roseta.dart';
import '../models/roseta_validation.dart';

abstract class RosetasState extends Equatable {
  const RosetasState();
  @override
  List<Object?> get props => [];
}

class RosetasInitial extends RosetasState {}
class RosetasLoading extends RosetasState {}

class RosetasLoaded extends RosetasState {
  final List<Roseta> rosetas;
  const RosetasLoaded(this.rosetas);
  @override
  List<Object?> get props => [rosetas];
}

class RosetaValidated extends RosetasState {
  final RosetaValidation validation;
  const RosetaValidated(this.validation);
  @override
  List<Object?> get props => [validation];
}

class RosetasError extends RosetasState {
  final String message;
  const RosetasError(this.message);
  @override
  List<Object?> get props => [message];
}