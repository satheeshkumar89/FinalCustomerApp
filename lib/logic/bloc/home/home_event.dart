import 'package:flutter/foundation.dart';

@immutable
abstract class HomeEvent {}

class LoadHomeData extends HomeEvent {
  final String? token;
  LoadHomeData({this.token});
}

class RefreshHomeData extends HomeEvent {}
