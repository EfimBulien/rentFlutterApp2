import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/domain/usecases/generate_lease_pdf_usecase.dart';
import 'package:flutter_final_app/domain/entities/lease_pdf_data.dart';
import 'package:flutter_final_app/presentation/bloc/lease_pdf_bloc/lease_pdf_event.dart';
import 'package:flutter_final_app/presentation/bloc/lease_pdf_bloc/lease_pdf_state.dart';

class LeasePdfBloc extends Bloc<LeasePdfEvent, LeasePdfState> {
  final GenerateLeasePdfUseCase generateLeasePdfUseCase;

  LeasePdfBloc({required this.generateLeasePdfUseCase})
      : super(LeasePdfInitial()) {
    on<GenerateLeasePdfEvent>(_onGenerateLeasePdf);
  }

  Future<void> _onGenerateLeasePdf(
    GenerateLeasePdfEvent event,
    Emitter<LeasePdfState> emit,
  ) async {
    emit(LeasePdfLoading());

    final data = LeasePdfData(
      lease: event.lease,
    );

    final failureOrSuccess = await generateLeasePdfUseCase(data);

    failureOrSuccess.fold(
      (failure) => emit(LeasePdfError(failure.message)),
      (_) => emit(LeasePdfGenerated()),
    );
  }
}
