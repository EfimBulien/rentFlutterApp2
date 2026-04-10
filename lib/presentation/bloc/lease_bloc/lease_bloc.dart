import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/domain/usecases/lease_usecases.dart';
import 'package:flutter_final_app/data/services/notification_service.dart';
import 'lease_event.dart';
import 'lease_state.dart';

class LeaseBloc extends Bloc<LeaseEvent, LeaseState> {
  final CreateLeaseUseCase createLeaseUseCase;
  final GetLeaseByIdUseCase getLeaseByIdUseCase;
  final GetTenantLeasesUseCase getTenantLeasesUseCase;
  final GetOwnerLeasesUseCase getOwnerLeasesUseCase;
  final GetPendingLeasesUseCase getPendingLeasesUseCase;
  final AcceptLeaseUseCase acceptLeaseUseCase;
  final RejectLeaseUseCase rejectLeaseUseCase;
  final TerminateLeaseUseCase terminateLeaseUseCase;
  final NotificationService notificationService;

  LeaseBloc({
    required this.createLeaseUseCase,
    required this.getLeaseByIdUseCase,
    required this.getTenantLeasesUseCase,
    required this.getOwnerLeasesUseCase,
    required this.getPendingLeasesUseCase,
    required this.acceptLeaseUseCase,
    required this.rejectLeaseUseCase,
    required this.terminateLeaseUseCase,
    required this.notificationService,
  }) : super(const LeaseInitial()) {
    on<CreateLeaseEvent>(_onCreateLease);
    on<GetLeaseEvent>(_onGetLease);
    on<GetTenantLeasesEvent>(_onGetTenantLeases);
    on<GetOwnerLeasesEvent>(_onGetOwnerLeases);
    on<GetPendingLeasesEvent>(_onGetPendingLeases);
    on<AcceptLeaseEvent>(_onAcceptLease);
    on<RejectLeaseEvent>(_onRejectLease);
    on<TerminateLeaseEvent>(_onTerminateLease);
  }

  Future<void> _onCreateLease(
    CreateLeaseEvent event,
    Emitter<LeaseState> emit,
  ) async {
    emit(const LeaseLoadingState());
    try {
      final result = await createLeaseUseCase(
        propertyId: event.propertyId,
        tenantId: event.tenantId,
        ownerId: event.ownerId,
        startDate: event.startDate,
        endDate: event.endDate,
        totalPrice: event.totalPrice,
        notes: event.notes,
      );

      await result.fold(
        (failure) async {
          emit(LeaseErrorState(failure.message));
        },
        (lease) async {
          emit(LeaseCreatedState(lease));
          String propertyTitle = 'Объект';
          try {
            final propertyDoc = await FirebaseFirestore.instance
                .collection('properties')
                .doc(event.propertyId)
                .get();
            if (propertyDoc.exists && propertyDoc.data() != null) {
              propertyTitle = propertyDoc.data()!['title'] as String?
                  ?? 'Объект';
            }
          } catch (e) {
            /// TODO Добавить обработку ошибок
          }
          
          // Показываем уведомление арендатору
          await notificationService.showLeaseCreated(
            propertyTitle: propertyTitle,
            startDate: _formatDate(lease.startDate),
            endDate: _formatDate(lease.endDate),
          );
        },
      );
    } catch (e) {
      emit(LeaseErrorState('Ошибка создания договора: $e'));
    }
  }

  Future<void> _onGetLease(
    GetLeaseEvent event,
    Emitter<LeaseState> emit,
  ) async {
    emit(const LeaseLoadingState());
    try {
      final result = await getLeaseByIdUseCase(event.leaseId);

      await result.fold(
        (failure) async {
          emit(LeaseErrorState(failure.message));
        },
        (lease) async {
          emit(LeaseLoadedState(lease));
        },
      );
    } catch (e) {
      emit(LeaseErrorState('Ошибка получения договора: $e'));
    }
  }

  Future<void> _onGetTenantLeases(
    GetTenantLeasesEvent event,
    Emitter<LeaseState> emit,
  ) async {
    emit(const LeaseLoadingState());
    try {
      final result = await getTenantLeasesUseCase(event.tenantId);

      await result.fold(
        (failure) async {
          emit(LeaseErrorState(failure.message));
        },
        (leases) async {
          if (leases.isEmpty) {
            emit(const LeaseEmptyState());
          } else {
            emit(LeasesLoadedState(leases));
          }
        },
      );
    } catch (e) {
      emit(LeaseErrorState('Ошибка получения договоров: $e'));
    }
  }

  Future<void> _onGetOwnerLeases(
    GetOwnerLeasesEvent event,
    Emitter<LeaseState> emit,
  ) async {
    emit(const LeaseLoadingState());
    try {
      final result = await getOwnerLeasesUseCase(event.ownerId);

      await result.fold(
        (failure) async {
          emit(LeaseErrorState(failure.message));
        },
        (leases) async {
          if (leases.isEmpty) {
            emit(const LeaseEmptyState());
          } else {
            emit(LeasesLoadedState(leases));
          }
        },
      );
    } catch (e) {
      emit(LeaseErrorState('Ошибка получения договоров: $e'));
    }
  }

  Future<void> _onGetPendingLeases(
    GetPendingLeasesEvent event,
    Emitter<LeaseState> emit,
  ) async {
    emit(const LeaseLoadingState());
    try {
      final result = await getPendingLeasesUseCase(event.ownerId);

      await result.fold(
        (failure) async {
          emit(LeaseErrorState(failure.message));
        },
        (leases) async {
          if (leases.isEmpty) {
            emit(const LeaseEmptyState());
          } else {
            emit(LeasesLoadedState(leases));
          }
        },
      );
    } catch (e) {
      emit(LeaseErrorState('Ошибка получения согласованных договоров: $e'));
    }
  }

  Future<void> _onAcceptLease(
    AcceptLeaseEvent event,
    Emitter<LeaseState> emit,
  ) async {
    emit(const LeaseLoadingState());
    try {
      final result = await acceptLeaseUseCase(event.leaseId);

      await result.fold(
        (failure) async {
          emit(LeaseErrorState(failure.message));
        },
        (_) async {
          emit(LeaseAcceptedState(event.leaseId));
          final leaseResult = await getLeaseByIdUseCase(event.leaseId);
          leaseResult.fold(
            (_) {},
            (lease) async {
              String propertyTitle = 'Объект';
              try {
                final propertyDoc = await FirebaseFirestore.instance
                    .collection('properties')
                    .doc(lease.propertyId)
                    .get();
                if (propertyDoc.exists && propertyDoc.data() != null) {
                  propertyTitle = propertyDoc.data()!['title'] as String? ?? 'Объект';
                }
              } catch (e) {
                /// TODO Добавить обработку ошибок
              }
              
              await notificationService.showLeaseAccepted(
                propertyTitle: propertyTitle,
              );
            },
          );
        },
      );
    } catch (e) {
      emit(LeaseErrorState('Ошибка принятия договора: $e'));
    }
  }

  Future<void> _onRejectLease(
    RejectLeaseEvent event,
    Emitter<LeaseState> emit,
  ) async {
    emit(const LeaseLoadingState());
    try {
      final result = await rejectLeaseUseCase(event.leaseId);

      await result.fold(
        (failure) async {
          emit(LeaseErrorState(failure.message));
        },
        (_) async {
          emit(LeaseRejectedState(event.leaseId));
          final leaseResult = await getLeaseByIdUseCase(event.leaseId);
          leaseResult.fold(
            (_) {},
            (lease) async {
              String propertyTitle = 'Объект';
              try {
                final propertyDoc = await FirebaseFirestore.instance
                    .collection('properties')
                    .doc(lease.propertyId)
                    .get();
                if (propertyDoc.exists && propertyDoc.data() != null) {
                  propertyTitle = propertyDoc.data()!['title'] as String?
                      ?? 'Объект';
                }
              } catch (e) {
                /// TODO Добавить обработку ошибок
              }
              
              await notificationService.showLeaseRejected(
                propertyTitle: propertyTitle,
              );
            },
          );
        },
      );
    } catch (e) {
      emit(LeaseErrorState('Ошибка отклонения договора: $e'));
    }
  }

  Future<void> _onTerminateLease(
    TerminateLeaseEvent event,
    Emitter<LeaseState> emit,
  ) async {
    emit(const LeaseLoadingState());
    try {
      final result = await terminateLeaseUseCase(event.leaseId);

      await result.fold(
        (failure) async {
          emit(LeaseErrorState(failure.message));
        },
        (_) async {
          emit(LeaseTerminatedState(event.leaseId));
          final leaseResult = await getLeaseByIdUseCase(event.leaseId);
          leaseResult.fold(
            (_) {},
            (lease) async {
              String propertyTitle = 'Объект';
              try {
                final propertyDoc = await FirebaseFirestore.instance
                    .collection('properties')
                    .doc(lease.propertyId)
                    .get();
                if (propertyDoc.exists && propertyDoc.data() != null) {
                  propertyTitle = propertyDoc.data()!['title'] as String?
                      ?? 'Объект';
                }
              } catch (e) {
                /// TODO Добавить обработку ошибок
              }
              
              await notificationService.showLeaseTerminated(
                propertyTitle: propertyTitle,
              );
            },
          );
        },
      );
    } catch (e) {
      emit(LeaseErrorState('Ошибка завершения договора: $e'));
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}
