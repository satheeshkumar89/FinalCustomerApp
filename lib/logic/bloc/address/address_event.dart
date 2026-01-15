import 'package:equatable/equatable.dart';
import '../../../data/models/address/address_model.dart';

abstract class AddressEvent extends Equatable {
  const AddressEvent();

  @override
  List<Object> get props => [];
}

class LoadAddressesEvent extends AddressEvent {
  final String? token;
  const LoadAddressesEvent({this.token});
}

class AddAddressEvent extends AddressEvent {
  final AddressModel address;
  final String? token;
  const AddAddressEvent(this.address, {this.token});
}

class UpdateAddressEvent extends AddressEvent {
  final int id;
  final AddressModel address;
  final String token;

  const UpdateAddressEvent(
      {required this.id, required this.address, required this.token});

  @override
  List<Object> get props => [id, address, token];
}

class DeleteAddressEvent extends AddressEvent {
  final int id;
  final String? token;
  const DeleteAddressEvent(this.id, {this.token});
}
