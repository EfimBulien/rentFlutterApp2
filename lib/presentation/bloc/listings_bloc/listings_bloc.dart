import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_final_app/domain/usecases/property_usecases.dart';
import 'listings_event.dart';
import 'listings_state.dart';

class ListingsBloc extends Bloc<ListingsEvent, ListingsState> {
  final GetPropertiesByUserIdUseCase getPropertiesByUserIdUseCase;
  final DeletePropertyUseCase deletePropertyUseCase;

  ListingsBloc({
    required this.getPropertiesByUserIdUseCase,
    required this.deletePropertyUseCase,
  }) : super(const ListingsInitial()) {
    on<LoadUserPropertiesEvent>(_onLoadUserProperties);
    on<RefreshUserPropertiesEvent>(_onRefreshUserProperties);
    on<DeletePropertyEvent>(_onDeleteProperty);
  }

  Future<void> _onLoadUserProperties(
    LoadUserPropertiesEvent event,
    Emitter<ListingsState> emit,
  ) async {
    emit(const ListingsLoadingState());

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        emit(const ListingsErrorState('Пользователь не авторизован'));
        return;
      }
      final result = await getPropertiesByUserIdUseCase(userId: userId);

      result.fold((failure) => emit(ListingsErrorState(failure.message)), (
        properties,
      ) {
        if (properties.isEmpty) {
          emit(const ListingsEmptyState());
        } else {
          emit(ListingsPropertiesLoadedState(properties));
        }
      });
    } catch (e) {
      emit(ListingsErrorState('Ошибка загрузки: $e'));
    }
  }

  Future<void> _onRefreshUserProperties(
    RefreshUserPropertiesEvent event,
    Emitter<ListingsState> emit,
  ) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        emit(const ListingsErrorState('Пользователь не авторизован'));
        return;
      }
      final result = await getPropertiesByUserIdUseCase(userId: userId);

      result.fold((failure) => emit(ListingsErrorState(failure.message)), (
        properties,
      ) {
        if (properties.isEmpty) {
          emit(const ListingsEmptyState());
        } else {
          emit(ListingsPropertiesLoadedState(properties));
        }
      });
    } catch (e) {
      emit(ListingsErrorState('Ошибка обновления: $e'));
    }
  }

  Future<void> _onDeleteProperty(
    DeletePropertyEvent event,
    Emitter<ListingsState> emit,
  ) async {
    try {
      final result = await deletePropertyUseCase(propertyId: event.propertyId);

      result.fold((failure) => emit(ListingsErrorState(failure.message)), (_) {
        emit(PropertyDeletedState(event.propertyId));
        add(const RefreshUserPropertiesEvent());
      });
    } catch (e) {
      emit(ListingsErrorState('Ошибка удаления: $e'));
    }
  }
}
