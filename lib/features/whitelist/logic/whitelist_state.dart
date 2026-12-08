import 'package:equatable/equatable.dart';
import '../models/whitelist_entry.dart';

abstract class WhitelistState extends Equatable {
  const WhitelistState();
  @override
  List<Object?> get props => [];
}

class WhitelistInitial extends WhitelistState {}

class WhitelistLoading extends WhitelistState {}

class WhitelistLoaded extends WhitelistState {
  final List<WhitelistEntry> entries;
  const WhitelistLoaded(this.entries);
  @override
  List<Object?> get props => [entries];
}

class WhitelistError extends WhitelistState {
  final String message;
  const WhitelistError(this.message);
  @override
  List<Object?> get props => [message];
}
