import 'package:equatable/equatable.dart';
import '../models/vehicle.dart';

abstract class VehiclesState extends Equatable {
  const VehiclesState();
  @override
  List<Object?> get props => [];
}

class VehiclesInitial extends VehiclesState {}

class VehiclesLoading extends VehiclesState {}

class VehiclesLoaded extends VehiclesState {
  final List<Vehicle> vehicles;
  const VehiclesLoaded(this.vehicles);
  @override
  List<Object?> get props => [vehicles];
}

class VehicleFound extends VehiclesState {
  final Vehicle vehicle;
  const VehicleFound(this.vehicle);
  @override
  List<Object?> get props => [vehicle];
}

class VehicleCreated extends VehiclesState {
  final int vehiculoId;
  const VehicleCreated(this.vehiculoId);
  @override
  List<Object?> get props => [vehiculoId];
}

class VehicleNotFound extends VehiclesState {
  final String placa;
  const VehicleNotFound(this.placa);
  @override
  List<Object?> get props => [placa];
}

class VehiclesError extends VehiclesState {
  final String message;
  const VehiclesError(this.message);
  @override
  List<Object?> get props => [message];
}
