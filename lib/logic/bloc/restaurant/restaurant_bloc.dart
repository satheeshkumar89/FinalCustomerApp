import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/restaurant_repository.dart';
import 'restaurant_event.dart';
import 'restaurant_state.dart';

class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  final RestaurantRepository _repository;

  RestaurantBloc({RestaurantRepository? repository})
      : _repository = repository ?? RestaurantRepository(),
        super(RestaurantInitial()) {
    on<LoadRestaurantDetails>(_onLoadRestaurantDetails);
  }

  Future<void> _onLoadRestaurantDetails(
    LoadRestaurantDetails event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(RestaurantLoading());
    try {
      final response =
          await _repository.getRestaurantDetails(event.id, token: event.token);
      if (response.success && response.data != null) {
        emit(RestaurantLoaded(response.data!));
      } else {
        emit(RestaurantError(response.message));
      }
    } catch (e) {
      emit(RestaurantError(e.toString()));
    }
  }
}
