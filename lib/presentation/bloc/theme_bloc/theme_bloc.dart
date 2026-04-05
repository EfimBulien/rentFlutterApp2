import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/theme_bloc/theme_event.dart';
import 'package:flutter_final_app/presentation/bloc/theme_bloc/theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(const LightThemeState()) {
    on<ThemeToggleEvent>(_onThemeToggle);
  }

  Future<void> _onThemeToggle(
    ThemeToggleEvent event,
    Emitter<ThemeState> emit,
  ) async {
    if (state is LightThemeState) {
      emit(const DarkThemeState());
    } else {
      emit(const LightThemeState());
    }
  }
}
