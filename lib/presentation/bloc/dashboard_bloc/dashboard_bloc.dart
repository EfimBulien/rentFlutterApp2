import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_final_app/domain/usecases/property_usecases.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetAllPropertiesUseCase getAllPropertiesUseCase;
  final AddToFavoritesUseCase addToFavoritesUseCase;
  final RemoveFromFavoritesUseCase removeFromFavoritesUseCase;
  final IsFavoriteUseCase isFavoriteUseCase;

  Map<String, bool> _favoriteStatus = {};

  DashboardBloc({
    required this.getAllPropertiesUseCase,
    required this.addToFavoritesUseCase,
    required this.removeFromFavoritesUseCase,
    required this.isFavoriteUseCase,
  }) : super(const DashboardInitial()) {
    on<LoadAllPropertiesEvent>(_onLoadAllProperties);
    on<RefreshAllPropertiesEvent>(_onRefreshAllProperties);
    on<AddPropertyToFavoritesEvent>(_onAddPropertyToFavorites);
    on<RemovePropertyFromFavoritesEvent>(_onRemovePropertyFromFavorites);
  }

  Future<void> _onLoadAllProperties(
    LoadAllPropertiesEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoadingState());

    try {
      final result = await getAllPropertiesUseCase();

      await result.fold(
        (failure) async {
          emit(DashboardErrorState(failure.message));
        },
        (properties) async {
          if (properties.isEmpty) {
            emit(const DashboardEmptyState());
          } else {
            
            await _loadFavoriteStatusForProperties(properties);
            final newFavoriteStatus = Map<String, bool>.from(_favoriteStatus);
            emit(DashboardPropertiesLoadedState(properties, newFavoriteStatus));
          }
        },
      );
    } catch (e) {
      emit(DashboardErrorState('Ошибка загрузки: $e'));
    }
  }

  Future<void> _onRefreshAllProperties(
    RefreshAllPropertiesEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final result = await getAllPropertiesUseCase();

      await result.fold(
        (failure) async {
          emit(DashboardErrorState(failure.message));
        },
        (properties) async {
          if (properties.isEmpty) {
            emit(const DashboardEmptyState());
          } else {
          
            await _loadFavoriteStatusForProperties(properties);
            
            final newFavoriteStatus = Map<String, bool>.from(_favoriteStatus);
            emit(DashboardPropertiesLoadedState(properties, newFavoriteStatus));
          }
        },
      );
    } catch (e) {
      emit(DashboardErrorState('Ошибка обновления: $e'));
    }
  }

  Future<void> _onAddPropertyToFavorites(
    AddPropertyToFavoritesEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        emit(const DashboardErrorState('Пользователь не авторизован'));
        return;
      }

      final result = await addToFavoritesUseCase(
        userId: userId,
        propertyId: event.propertyId,
      );

      result.fold(
        (failure) {
          emit(DashboardErrorState(failure.message));
        },
        (_) {
          _favoriteStatus[event.propertyId] = true;

        
          if (state is DashboardPropertiesLoadedState) {
            final currentState = state as DashboardPropertiesLoadedState;
            final newFavoriteStatus = Map<String, bool>.from(_favoriteStatus);
            emit(
              DashboardPropertiesLoadedState(
                currentState.properties,
                newFavoriteStatus,
              ),
            );
          }
        },
      );
    } catch (e) {
      emit(DashboardErrorState('Ошибка: $e'));
    }
  }

  Future<void> _onRemovePropertyFromFavorites(
    RemovePropertyFromFavoritesEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        emit(const DashboardErrorState('Пользователь не авторизован'));
        return;
      }

      final result = await removeFromFavoritesUseCase(
        userId: userId,
        propertyId: event.propertyId,
      );

      result.fold(
        (failure) {
          emit(DashboardErrorState(failure.message));
        },
        (_) {
          _favoriteStatus[event.propertyId] = false;

          if (state is DashboardPropertiesLoadedState) {
            final currentState = state as DashboardPropertiesLoadedState;
            final newFavoriteStatus = Map<String, bool>.from(_favoriteStatus);
            emit(
              DashboardPropertiesLoadedState(
                currentState.properties,
                newFavoriteStatus,
              ),
            );
          }
        },
      );
    } catch (e) {
      emit(DashboardErrorState('Ошибка: $e'));
    }
  }

  Future<void> _loadFavoriteStatusForProperties(dynamic properties) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      for (final property in properties) {
        final result = await isFavoriteUseCase(
          userId: userId,
          propertyId: property.id,
        );

        result.fold((failure) => null, (isFavorite) {
          _favoriteStatus[property.id] = isFavorite;
        });
      }
    } catch (e) {
      print('Ошибка при загрузке статуса избранного: $e');
    }
  }
}
