import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/home_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _homeRepository;
  String? _token;

  HomeBloc({HomeRepository? homeRepository})
      : _homeRepository = homeRepository ?? HomeRepository(),
        super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<RefreshHomeData>(_onRefreshHomeData);
  }

  Future<void> _onLoadHomeData(
    LoadHomeData event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());
    if (event.token != null) {
      _token = event.token;
    }
    try {
      final response = await _homeRepository.getHomeData(token: _token);
      if (response.success && response.data != null) {
        emit(HomeLoaded(response.data!));
      } else {
        emit(HomeError(response.message));
      }
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> _onRefreshHomeData(
    RefreshHomeData event,
    Emitter<HomeState> emit,
  ) async {
    // Keep current state or show loading overlay?
    // Usually refresh happens with a pull-to-refresh which manages its own loading indicator.
    // But we can emit Loading if we want to block UI.
    // For now, let's just re-fetch.
    try {
      final response = await _homeRepository.getHomeData(token: _token);
      if (response.success && response.data != null) {
        emit(HomeLoaded(response.data!));
      } else {
        emit(HomeError(response.message));
      }
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
