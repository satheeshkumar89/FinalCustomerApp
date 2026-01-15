import 'package:flutter/foundation.dart';
import '../../../data/models/restaurant/restaurant_details_model.dart';

@immutable
abstract class RestaurantState {}

class RestaurantInitial extends RestaurantState {}

class RestaurantLoading extends RestaurantState {}

class RestaurantLoaded extends RestaurantState {
  final RestaurantDetailsModel restaurant;

  RestaurantLoaded(this.restaurant);
}

class RestaurantError extends RestaurantState {
  final String message;

  RestaurantError(this.message);
}
