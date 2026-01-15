import 'package:equatable/equatable.dart';
import '../../../data/models/customer/customer_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final CustomerModel profile;

  const ProfileLoaded(this.profile);

  @override
  List<Object> get props => [profile];
}

class ProfileUpdateSuccess extends ProfileLoaded {
  final String message;

  const ProfileUpdateSuccess(super.profile,
      {this.message = 'Profile updated successfully'});

  @override
  List<Object> get props => [profile, message];
}

class ProfileError extends ProfileState {
  final String message;

  const ProfileError(this.message);

  @override
  List<Object> get props => [message];
}
