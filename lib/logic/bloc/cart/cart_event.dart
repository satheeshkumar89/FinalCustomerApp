import 'package:flutter/foundation.dart';
import '../../../data/models/cart/cart_item_model.dart';

@immutable
abstract class CartEvent {}

class AddToCartEvent extends CartEvent {
  final CartItemModel cartItem;
  final String? token;

  AddToCartEvent(this.cartItem, {this.token});
}

class LoadCartEvent extends CartEvent {
  final String? token;

  LoadCartEvent({this.token});
}

class UpdateCartItemEvent extends CartEvent {
  final int itemId;
  final int quantity;
  final String? token;

  UpdateCartItemEvent(this.itemId, this.quantity, {this.token});
}

class RemoveCartItemEvent extends CartEvent {
  final int itemId;
  final String? token;

  RemoveCartItemEvent(this.itemId, {this.token});
}
