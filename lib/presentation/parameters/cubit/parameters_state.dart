part of 'parameters_cubit.dart';

abstract class ParametersState extends Equatable {
  const ParametersState();

  @override
  List<Object> get props => [];
}

class ParametersInitial extends ParametersState {}

class ParametersLoading extends ParametersState {}

class ParametersLoaded extends ParametersState {
  final List<ParameterTable> tables;

  const ParametersLoaded({required this.tables});

  @override
  List<Object> get props => [tables];
}

class ParametersError extends ParametersState {
  final String message;

  const ParametersError({required this.message});

  @override
  List<Object> get props => [message];
}