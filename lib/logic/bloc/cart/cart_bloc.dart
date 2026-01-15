import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_exception.dart';
import '../../../data/repositories/cart_repository.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository _cartRepository;

  CartBloc({CartRepository? cartRepository})
      : _cartRepository = cartRepository ?? CartRepository(),
        super(CartInitial()) {
    on<AddToCartEvent>(_onAddToCart);
    on<LoadCartEvent>(_onLoadCart);
    on<UpdateCartItemEvent>(_onUpdateCartItem);
    on<RemoveCartItemEvent>(_onRemoveCartItem);
  }

  Future<void> _onAddToCart(
    AddToCartEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(CartLoading());
    try {
      final response =
          await _cartRepository.addToCart(event.cartItem, token: event.token);
      if (response.success && response.data != null) {
        emit(CartItemAdded(response.data!));
      } else {
        emit(CartError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(CartError(e.message));
      } else {
        emit(CartError(e.toString()));
      }
    }
  }

  Future<void> _onLoadCart(
    LoadCartEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(CartLoading());
    try {
      final response = await _cartRepository.getCart(token: event.token);
      if (response.success && response.data != null) {
        emit(CartLoaded(response.data!));
      } else {
        emit(CartError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(CartError(e.message));
      } else {
        emit(CartError(e.toString()));
      }
    }
  }

  Future<void> _onUpdateCartItem(
    UpdateCartItemEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(CartLoading());
    try {
      final response = await _cartRepository
          .updateCartItem(event.itemId, event.quantity, token: event.token);
      if (response.success && response.data != null) {
        emit(CartLoaded(response.data!));
      } else {
        emit(CartError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(CartError(e.message));
      } else {
        emit(CartError(e.toString()));
      }
    }
  }

  Future<void> _onRemoveCartItem(
    RemoveCartItemEvent event,
    Emitter<CartState> emit,
  ) async {
    emit(CartLoading());
    try {
      final response = await _cartRepository.removeCartItem(event.itemId,
          token: event.token);
      if (response.success && response.data != null) {
        emit(CartLoaded(response.data!));
      } else {
        emit(CartError(response.message));
      }
    } catch (e) {
      if (e is ApiException) {
        emit(CartError(e.message));
      } else {
        emit(CartError(e.toString()));
      }
    }
  }
}
