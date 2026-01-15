import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

class LoadProfile extends ProfileEvent {
  final String token;

  const LoadProfile(this.token);

  @override
  List<Object> get props => [token];
}

class UpdateProfile extends ProfileEvent {
  final String token;
  final String? fullName;
  final String? email;
  final String? profilePhoto;

  const UpdateProfile({
    required this.token,
    this.fullName,
    this.email,
    this.profilePhoto,
  });

  @override
  List<Object> get props =>
      [token, fullName ?? '', email ?? '', profilePhoto ?? ''];
}
