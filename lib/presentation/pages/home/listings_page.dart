import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/config/app_router.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_event.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_state.dart';

class ListingsPage extends StatefulWidget {
  const ListingsPage({Key? key}) : super(key: key);

  @override
  State<ListingsPage> createState() => _ListingsPageState();
}

class _ListingsPageState extends State<ListingsPage> {
  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  void _loadListings() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthenticatedState) {
      context.read<PropertyBloc>().add(
        GetMyPropertiesEvent(userId: authState.user.uid),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PropertyBloc, PropertyState>(
      listener: (context, state) {
        // Перезагружаем список после создания или редактирования
        if (state is PropertyCreatedState ||
            state is PropertyUpdatedState ||
            state is PropertyDeletedState) {
          Future.delayed(const Duration(milliseconds: 500), _loadListings);
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is! AuthenticatedState) {
            return const Center(child: CircularProgressIndicator());
          }

          return BlocBuilder<PropertyBloc, PropertyState>(
            builder: (context, propertyState) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Мои объявления',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 24),

                    // Кнопка добавления объявления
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

                    if (propertyState is PropertyLoadingState)
                      const Center(child: CircularProgressIndicator())
                    else if (propertyState is MyPropertiesLoadedState)
                      if (propertyState.properties.isEmpty)
                        Center(
                          child: Column(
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
                                'Создайте первое объявление, чтобы'
                                ' начать продавать недвижимость',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: 200,
                                child: ElevatedButton(
                                  onPressed: () {
                                    AppRouter.navigate(
                                      context,
                                      AppRouter.addProperty,
                                    );
                                  },
                                  child: const Text('Создать объявление'),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: propertyState.properties.length,
                          itemBuilder: (context, index) {
                            final property = propertyState.properties[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                property.title,
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.titleMedium,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                property.address,
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.bodySmall,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'edit') {
                                              AppRouter.navigate(
                                                context,
                                                AppRouter.addProperty,
                                                arguments: property,
                                              );
                                            } else if (value == 'delete') {
                                              _showDeleteDialog(
                                                context,
                                                property.id,
                                              );
                                            }
                                          },
                                          itemBuilder: (BuildContext context) =>
                                              [
                                                const PopupMenuItem(
                                                  value: 'edit',
                                                  child: Text('Редактировать'),
                                                ),
                                                const PopupMenuItem(
                                                  value: 'delete',
                                                  child: Text('Удалить'),
                                                ),
                                              ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _PropertyInfoChip(
                                            icon: Icons.square_foot_outlined,
                                            label:
                                                '${property.area.toInt()} м²',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _PropertyInfoChip(
                                            icon: Icons.meeting_room_outlined,
                                            label: '${property.rooms} комн.',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _PropertyInfoChip(
                                            icon: Icons.currency_ruble_outlined,
                                            label: '${property.price ~/ 1000} тысяч ₽',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                    else if (propertyState is PropertyErrorState)
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 80,
                              color: Theme.of(
                                context,
                              ).colorScheme.error.withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Ошибка при загрузке',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _loadListings,
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      )
                    else
                      Center(
                        child: Column(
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
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String propertyId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить объявление?'),
        content: const Text('Это действие невозможно отменить'),
        actions: [
          TextButton(
            onPressed: () => AppRouter.goBack(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              context.read<PropertyBloc>().add(
                DeletePropertyEvent(propertyId: propertyId),
              );
              AppRouter.goBack(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Объявление удалено'),
                  backgroundColor: Colors.green,
                ),
              );
              _loadListings();
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _PropertyInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PropertyInfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
