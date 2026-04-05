import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_final_app/domain/usecases/property_usecases.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final GetFavoritesUseCase getFavoritesUseCase;
  final RemoveFromFavoritesUseCase removeFromFavoritesUseCase;

  FavoritesBloc({
    required this.getFavoritesUseCase,
    required this.removeFromFavoritesUseCase,
  }) : super(const FavoritesInitial()) {
    on<LoadFavoritesEvent>(_onLoadFavorites);
    on<RefreshFavoritesEvent>(_onRefreshFavorites);
    on<RemoveFromFavoritesEvent>(_onRemoveFromFavorites);
  }

  Future<void> _onLoadFavorites(
    LoadFavoritesEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(const FavoritesLoadingState());

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        emit(const FavoritesErrorState('Пользователь не авторизован'));
        return;
      }
      final result = await getFavoritesUseCase(userId: userId);

      result.fold((failure) => emit(FavoritesErrorState(failure.message)), (
        favorites,
      ) {
        if (favorites.isEmpty) {
          emit(const FavoritesEmptyState());
        } else {
          emit(FavoritesLoadedState(favorites));
        }
      });
    } catch (e) {
      emit(FavoritesErrorState('Ошибка загрузки: $e'));
    }
  }

  Future<void> _onRefreshFavorites(
    RefreshFavoritesEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        emit(const FavoritesErrorState('Пользователь не авторизован'));
        return;
      }
      final result = await getFavoritesUseCase(userId: userId);

      result.fold((failure) => emit(FavoritesErrorState(failure.message)), (
        favorites,
      ) {
        if (favorites.isEmpty) {
          emit(const FavoritesEmptyState());
        } else {
          emit(FavoritesLoadedState(favorites));
        }
      });
    } catch (e) {
      emit(FavoritesErrorState('Ошибка обновления: $e'));
    }
  }

  Future<void> _onRemoveFromFavorites(
    RemoveFromFavoritesEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        emit(const FavoritesErrorState('Пользователь не авторизован'));
        return;
      }
      final result = await removeFromFavoritesUseCase(
        userId: userId,
        propertyId: event.propertyId,
      );

      result.fold((failure) => emit(FavoritesErrorState(failure.message)), (_) {
        emit(RemovedFromFavoritesState(event.propertyId));
        add(const RefreshFavoritesEvent());
      });
    } catch (e) {
      emit(FavoritesErrorState('Ошибка удаления: $e'));
    }
  }
}
