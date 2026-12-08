import 'package:equatable/equatable.dart';

abstract class ExitState extends Equatable {
  const ExitState();
  @override
  List<Object?> get props => [];
}

class ExitInitial extends ExitState {}
class ExitLoading extends ExitState {}

class ExitRegistered extends ExitState {
  final String placa;
  const ExitRegistered(this.placa);
  @override
  List<Object?> get props => [placa];
}

class ExitError extends ExitState {
  final String message;
  const ExitError(this.message);
  @override
  List<Object?> get props => [message];
}