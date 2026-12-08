import 'package:equatable/equatable.dart';
import '../models/entry.dart';

abstract class InsideState extends Equatable {
  const InsideState();
  @override
  List<Object?> get props => [];
}

class InsideInitial extends InsideState {}
class InsideLoading extends InsideState {}

class InsideLoaded extends InsideState {
  final List<Entry> entries;
  const InsideLoaded(this.entries);
  @override
  List<Object?> get props => [entries];
}

class InsideError extends InsideState {
  final String message;
  const InsideError(this.message);
  @override
  List<Object?> get props => [message];
}