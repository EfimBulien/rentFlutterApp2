import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/config/app_router.dart';
import 'package:flutter_final_app/presentation/bloc/listings_bloc/listings_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/listings_bloc/listings_event.dart';
import 'package:flutter_final_app/presentation/bloc/listings_bloc/listings_state.dart';

class ListingsPage extends StatefulWidget {
  const ListingsPage({Key? key}) : super(key: key);

  @override
  State<ListingsPage> createState() => _ListingsPageState();
}

class _ListingsPageState extends State<ListingsPage> {
  @override
  void initState() {
    super.initState();
    context.read<ListingsBloc>().add(const LoadUserPropertiesEvent());
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<ListingsBloc>().add(const RefreshUserPropertiesEvent());
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Мои объявления',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  AppRouter.navigate(context, AppRouter.addProperty);
                },
                icon: const Icon(Icons.add),
                label: const Text('Добавить объявление'),
              ),
            ),
            const SizedBox(height: 32),

            BlocListener<ListingsBloc, ListingsState>(
              listener: (context, state) {
                // Показываем уведомление об удалении
                if (state is PropertyDeletedState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Объявление удалено')),
                  );
                }
              },
              child: BlocBuilder<ListingsBloc, ListingsState>(
                builder: (context, state) {
                  if (state is ListingsLoadingState) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  } else if (state is ListingsPropertiesLoadedState) {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.properties.length,
                      itemBuilder: (context, index) {
                        final property = state.properties[index];
                        return _UserPropertyCard(
                          property: property,
                          onEdit: () {
                            AppRouter.navigate(
                              context,
                              AppRouter.addProperty,
                              arguments: property,
                            );
                          },
                          onDelete: () {
                            _showDeleteConfirmation(context, property.id);
                          },
                        );
                      },
                    );
                  } else if (state is ListingsEmptyState) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.apartment_outlined,
                            size: 80,
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Объявлений еще нет',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Создайте первое объявление,\nчтобы начать продавать',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              AppRouter.navigate(
                                context,
                                AppRouter.addProperty,
                              );
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Создать объявление'),
                          ),
                        ],
                      ),
                    );
                  } else if (state is ListingsErrorState) {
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
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              context.read<ListingsBloc>().add(
                                const RefreshUserPropertiesEvent(),
                              );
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
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String propertyId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить объявление?'),
        content: const Text(
          'Это действие нельзя отменить. Объявление будет удалено навсегда.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              Navigator.pop(context);
              context.read<ListingsBloc>().add(DeletePropertyEvent(propertyId));
            },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }
}

class _UserPropertyCard extends StatelessWidget {
  final dynamic property;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _UserPropertyCard({
    required this.property,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Плейсхолдер - фото добавим позже
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Icon(
              Icons.apartment,
              size: 64,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.5),
            ),
          ),

          // Содержимое
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.address,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Описание
                Text(
                  property.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),

                // Характеристики
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _PropertyFeature(
                      icon: Icons.door_sliding,
                      label: '${property.rooms} комн.',
                    ),
                    _PropertyFeature(
                      icon: Icons.straighten,
                      label: '${property.area.toStringAsFixed(0)} м²',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Цена и кнопки
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${property.price.toStringAsFixed(0)} ₽',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit),
                          label: const Text('Редактировать'),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: Theme.of(context).colorScheme.error,
                          onPressed: onDelete,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyFeature extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PropertyFeature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
