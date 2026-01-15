import 'package:equatable/equatable.dart';
import '../../../data/models/address/address_model.dart';

abstract class AddressState extends Equatable {
  const AddressState();

  @override
  List<Object> get props => [];
}

class AddressInitial extends AddressState {}

class AddressLoading extends AddressState {}

class AddressLoaded extends AddressState {
  final List<AddressModel> addresses;
  const AddressLoaded(this.addresses);

  @override
  List<Object> get props => [addresses];
}

class AddressOperationSuccess extends AddressState {
  final String message;
  const AddressOperationSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class AddressError extends AddressState {
  final String message;
  const AddressError(this.message);

  @override
  List<Object> get props => [message];
}
