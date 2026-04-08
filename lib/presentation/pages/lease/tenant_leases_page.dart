import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_event.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_state.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_pdf_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_pdf_event.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_pdf_state.dart';

/// Страница договоров пользователя (как арендатор)
class TenantLeasesPage extends StatefulWidget {
  const TenantLeasesPage({Key? key}) : super(key: key);

  @override
  State<TenantLeasesPage> createState() => _TenantLeasesPageState();
}

class _TenantLeasesPageState extends State<TenantLeasesPage> {
  @override
  void initState() {
    super.initState();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      context.read<LeaseBloc>().add(GetTenantLeasesEvent(userId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LeaseBloc, LeaseState>(
      listener: (context, state) {
        if (state is LeaseTerminatedState) {
          // Перезагружаем список после завершения договора
          final userId = FirebaseAuth.instance.currentUser?.uid;
          if (userId != null) {
            context.read<LeaseBloc>().add(GetTenantLeasesEvent(userId));
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Мои аренды'), elevation: 0),
        body: BlocBuilder<LeaseBloc, LeaseState>(
          builder: (context, state) {
            if (state is LeaseLoadingState) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              );
            } else if (state is LeasesLoadedState) {
              if (state.leases.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 80,
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'У вас нет договоров аренды',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Приступайте к поиску квартир',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  final userId = FirebaseAuth.instance.currentUser?.uid;
                  if (userId != null) {
                    context.read<LeaseBloc>().add(GetTenantLeasesEvent(userId));
                  }
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.leases.length,
                  itemBuilder: (context, index) {
                    final lease = state.leases[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Аренда объявления',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      FutureBuilder<String>(
                                        future: _getPropertyTitle(
                                          lease.propertyId,
                                        ),
                                        builder: (context, snapshot) {
                                          String title = '';
                                          if (snapshot.connectionState ==
                                              ConnectionState.done) {
                                            title =
                                                snapshot.data ?? 'Объявление';
                                          } else {
                                            title = 'Загрузка...';
                                          }
                                          return Text(
                                            title,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(
                                      lease.status,
                                    ).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    _getStatusLabel(lease.status),
                                    style: TextStyle(
                                      color: _getStatusColor(lease.status),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _LeaseInfoColumn(
                                  label: 'Дата начала',
                                  value: _formatDate(lease.startDate),
                                ),
                                _LeaseInfoColumn(
                                  label: 'Дата окончания',
                                  value: _formatDate(lease.endDate),
                                ),
                                _LeaseInfoColumn(
                                  label: 'Общая сумма',
                                  value:
                                      '${lease.totalPrice.toStringAsFixed(0)} ₽',
                                ),
                              ],
                            ),
                            if (lease.notes != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Условия договора:',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      lease.notes!,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            if (lease.status == 'pending')
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Colors.orange,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Ожидает подтверждения арендодателя',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: Colors.orange),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (lease.status == 'rejected')
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.cancel,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Отклонено арендодателем',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              Text(
                                'Создан: ${_formatDate(lease.createdAt)}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Colors.grey),
                              ),
                            const SizedBox(height: 16),
                            BlocConsumer<LeasePdfBloc, LeasePdfState>(
                              listener: (context, pdfState) {
                                if (pdfState is LeasePdfGenerated) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('PDF договор создан'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                } else if (pdfState is LeasePdfError) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(pdfState.message),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                              builder: (context, pdfState) {
                                if (pdfState is LeasePdfLoading) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                return SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _showPdfGenerationDialog(context, lease),
                                    icon: const Icon(Icons.picture_as_pdf),
                                    label: const Text('Скачать PDF'),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            } else if (state is LeaseErrorState) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 80,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        final userId = FirebaseAuth.instance.currentUser?.uid;
                        if (userId != null) {
                          context.read<LeaseBloc>().add(
                            GetTenantLeasesEvent(userId),
                          );
                        }
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Попробовать снова'),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Ожидание';
      case 'accepted':
        return 'Принят';
      case 'rejected':
        return 'Отклонен';
      case 'terminated':
        return 'Завершен';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'terminated':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  /// Загружает название объявления из Firestore
  Future<String> _getPropertyTitle(String propertyId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('properties')
          .doc(propertyId)
          .get();
      return doc.data()?['title'] as String? ?? 'Объявление';
    } catch (e) {
      return 'Объявление';
    }
  }

  void _showPdfGenerationDialog(BuildContext context, dynamic lease) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Скачать PDF договор'),
        content: const Text(
          'Все данные (ФИО, объект недвижимости) будут автоматически '
          'загружены из базы данных.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              context.read<LeasePdfBloc>().add(
                    GenerateLeasePdfEvent(lease: lease),
                  );
            },
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Скачать'),
          ),
        ],
      ),
    );
  }
}

class _LeaseInfoColumn extends StatelessWidget {
  final String label;
  final String value;

  const _LeaseInfoColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
