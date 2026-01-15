import 'package:flutter_bloc/flutter_bloc.dart';
import 'address_event.dart';
import 'address_state.dart';
import '../../../data/repositories/address_repository.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final AddressRepository _repository;

  AddressBloc(this._repository) : super(AddressInitial()) {
    on<LoadAddressesEvent>(_onLoadAddresses);
    on<AddAddressEvent>(_onAddAddress);
    on<UpdateAddressEvent>(_onUpdateAddress);
    on<DeleteAddressEvent>(_onDeleteAddress);
  }

  Future<void> _onLoadAddresses(
    LoadAddressesEvent event,
    Emitter<AddressState> emit,
  ) async {
    emit(AddressLoading());
    try {
      if (event.token == null) {
        emit(const AddressError('Authentication token missing'));
        return;
      }
      final addresses = await _repository.getAddresses(event.token!);
      emit(AddressLoaded(addresses));
    } catch (e) {
      emit(AddressError(e.toString()));
    }
  }

  Future<void> _onAddAddress(
    AddAddressEvent event,
    Emitter<AddressState> emit,
  ) async {
    emit(AddressLoading());
    try {
      if (event.token == null) {
        emit(const AddressError('Authentication token missing'));
        return;
      }
      await _repository.addAddress(event.address, event.token!);
      emit(const AddressOperationSuccess('Address added successfully'));
      // Reload addresses
      add(LoadAddressesEvent(token: event.token));
    } catch (e) {
      emit(AddressError(e.toString()));
    }
  }

  Future<void> _onUpdateAddress(
    UpdateAddressEvent event,
    Emitter<AddressState> emit,
  ) async {
    emit(AddressLoading());
    try {
      await _repository.updateAddress(event.id, event.address, event.token);
      final addresses = await _repository.getAddresses(event.token);
      emit(const AddressOperationSuccess('Address updated successfully'));
      emit(AddressLoaded(addresses));
    } catch (e) {
      emit(AddressError(e.toString()));
    }
  }

  Future<void> _onDeleteAddress(
    DeleteAddressEvent event,
    Emitter<AddressState> emit,
  ) async {
    emit(AddressLoading());
    try {
      if (event.token == null) {
        emit(const AddressError('Authentication token missing'));
        return;
      }
      await _repository.deleteAddress(event.id, event.token!);
      emit(const AddressOperationSuccess('Address deleted successfully'));
      // Reload addresses
      add(LoadAddressesEvent(token: event.token));
    } catch (e) {
      emit(AddressError(e.toString()));
    }
  }
}
