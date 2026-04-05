import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/domain/usecases/property_usecases.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_event.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_state.dart';

class PropertyBloc extends Bloc<PropertyEvent, PropertyState> {
  final CreatePropertyUseCase createPropertyUseCase;
  final UpdatePropertyUseCase updatePropertyUseCase;
  final DeletePropertyUseCase deletePropertyUseCase;
  final GetAllPropertiesUseCase getAllPropertiesUseCase;
  final GetPropertiesByUserIdUseCase getPropertiesByUserIdUseCase;
  final GetPropertyByIdUseCase getPropertyByIdUseCase;
  final AddToFavoritesUseCase addToFavoritesUseCase;
  final RemoveFromFavoritesUseCase removeFromFavoritesUseCase;
  final GetFavoritesUseCase getFavoritesUseCase;
  final IsFavoriteUseCase isFavoriteUseCase;

  PropertyBloc({
    required this.createPropertyUseCase,
    required this.updatePropertyUseCase,
    required this.deletePropertyUseCase,
    required this.getAllPropertiesUseCase,
    required this.getPropertiesByUserIdUseCase,
    required this.getPropertyByIdUseCase,
    required this.addToFavoritesUseCase,
    required this.removeFromFavoritesUseCase,
    required this.getFavoritesUseCase,
    required this.isFavoriteUseCase,
  }) : super(const PropertyInitialState()) {
    on<GetAllPropertiesEvent>(_onGetAllProperties);
    on<GetMyPropertiesEvent>(_onGetMyProperties);
    on<CreatePropertyEvent>(_onCreateProperty);
    on<UpdatePropertyEvent>(_onUpdateProperty);
    on<DeletePropertyEvent>(_onDeleteProperty);
    on<AddToFavoritesEvent>(_onAddToFavorites);
    on<RemoveFromFavoritesEvent>(_onRemoveFromFavorites);
    on<GetFavoritesEvent>(_onGetFavorites);
    on<IsFavoriteEvent>(_onIsFavorite);
  }

  Future<void> _onGetAllProperties(
    GetAllPropertiesEvent event,
    Emitter<PropertyState> emit,
  ) async {
    emit(const PropertyLoadingState());

    final result = await getAllPropertiesUseCase.call();

    result.fold(
      (failure) => emit(PropertyErrorState(message: failure.message)),
      (properties) => emit(AllPropertiesLoadedState(properties: properties)),
    );
  }

  Future<void> _onGetMyProperties(
    GetMyPropertiesEvent event,
    Emitter<PropertyState> emit,
  ) async {
    emit(const PropertyLoadingState());

    try {
      final result = await getPropertiesByUserIdUseCase.call(
        userId: event.userId,
      );

      result.fold(
        (failure) {
          print('PropertyBloc Error: ${failure.message}');
          emit(PropertyErrorState(message: failure.message));
        },
        (properties) {
          print('PropertyBloc Success: ${properties.length} properties loaded');
          emit(MyPropertiesLoadedState(properties: properties));
        },
      );
    } catch (e) {
      print('PropertyBloc Exception: $e');
      emit(PropertyErrorState(message: 'Ошибка: $e'));
    }
  }

  Future<void> _onCreateProperty(
    CreatePropertyEvent event,
    Emitter<PropertyState> emit,
  ) async {
    emit(const PropertyLoadingState());

    final result = await createPropertyUseCase.call(property: event.property);

    result.fold(
      (failure) => emit(PropertyErrorState(message: failure.message)),
      (property) => emit(PropertyCreatedState(property: property)),
    );
  }

  Future<void> _onUpdateProperty(
    UpdatePropertyEvent event,
    Emitter<PropertyState> emit,
  ) async {
    emit(const PropertyLoadingState());

    final result = await updatePropertyUseCase.call(property: event.property);

    result.fold(
      (failure) => emit(PropertyErrorState(message: failure.message)),
      (_) => emit(const PropertyUpdatedState()),
    );
  }

  Future<void> _onDeleteProperty(
    DeletePropertyEvent event,
    Emitter<PropertyState> emit,
  ) async {
    emit(const PropertyLoadingState());

    final result = await deletePropertyUseCase.call(
      propertyId: event.propertyId,
    );

    result.fold(
      (failure) => emit(PropertyErrorState(message: failure.message)),
      (_) => emit(const PropertyDeletedState()),
    );
  }

  Future<void> _onAddToFavorites(
    AddToFavoritesEvent event,
    Emitter<PropertyState> emit,
  ) async {
    final result = await addToFavoritesUseCase.call(
      userId: event.userId,
      propertyId: event.propertyId,
    );

    result.fold(
      (failure) => emit(PropertyErrorState(message: failure.message)),
      (_) => emit(const PropertyAddedToFavoritesState()),
    );
  }

  Future<void> _onRemoveFromFavorites(
    RemoveFromFavoritesEvent event,
    Emitter<PropertyState> emit,
  ) async {
    final result = await removeFromFavoritesUseCase.call(
      userId: event.userId,
      propertyId: event.propertyId,
    );

    result.fold(
      (failure) => emit(PropertyErrorState(message: failure.message)),
      (_) => emit(const PropertyRemovedFromFavoritesState()),
    );
  }

  Future<void> _onGetFavorites(
    GetFavoritesEvent event,
    Emitter<PropertyState> emit,
  ) async {
    emit(const PropertyLoadingState());

    final result = await getFavoritesUseCase.call(userId: event.userId);

    result.fold(
      (failure) => emit(PropertyErrorState(message: failure.message)),
      (properties) => emit(FavoritesLoadedState(properties: properties)),
    );
  }

  Future<void> _onIsFavorite(
    IsFavoriteEvent event,
    Emitter<PropertyState> emit,
  ) async {
    final result = await isFavoriteUseCase.call(
      userId: event.userId,
      propertyId: event.propertyId,
    );

    result.fold(
      (failure) => emit(PropertyErrorState(message: failure.message)),
      (isFavorite) => emit(
        IsFavoriteState(isFavorite: isFavorite, propertyId: event.propertyId),
      ),
    );
  }
}
