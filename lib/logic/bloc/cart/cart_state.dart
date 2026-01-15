import 'package:flutter/foundation.dart';
import '../../../data/models/cart/cart_model.dart';

@immutable
abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartItemAdded extends CartState {
  final CartModel cart;
  CartItemAdded(this.cart);
}

class CartLoaded extends CartState {
  final CartModel cart;
  CartLoaded(this.cart);
}

class CartError extends CartState {
  final String message;
  CartError(this.message);
}
