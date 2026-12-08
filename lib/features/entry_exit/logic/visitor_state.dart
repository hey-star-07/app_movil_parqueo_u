import 'package:equatable/equatable.dart';

abstract class VisitorState extends Equatable {
  const VisitorState();
  @override
  List<Object?> get props => [];
}

class VisitorInitial extends VisitorState {}
class VisitorLoading extends VisitorState {}

class VisitorRegistered extends VisitorState {
  final int visitanteId;
  final int ingresoId;
  const VisitorRegistered(this.visitanteId, this.ingresoId);
  @override
  List<Object?> get props => [visitanteId, ingresoId];
}

class VisitorError extends VisitorState {
  final String message;
  const VisitorError(this.message);
  @override
  List<Object?> get props => [message];
}