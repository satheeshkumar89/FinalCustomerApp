import 'package:equatable/equatable.dart';

abstract class RestaurantEvent extends Equatable {
  const RestaurantEvent();

  @override
  List<Object> get props => [];
}

class LoadRestaurantDetails extends RestaurantEvent {
  final int id;
  final String? token;

  const LoadRestaurantDetails(this.id, {this.token});

  @override
  List<Object> get props => [id, token ?? ''];
}
