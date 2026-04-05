import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_event.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_state.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late TextEditingController _searchController;
  List<PropertyEntity> _allProperties = [];
  List<PropertyEntity> _filteredProperties = [];
  Map<String, bool> _favoriteStatus = {};

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _loadAllProperties();
    _searchController.addListener(_filterProperties);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadAllProperties() {
    context.read<PropertyBloc>().add(const GetAllPropertiesEvent());
  }

  void _filterProperties() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredProperties = _allProperties
          .where(
            (property) =>
                property.title.toLowerCase().contains(query) ||
                property.description.toLowerCase().contains(query) ||
                property.address.toLowerCase().contains(query),
          )
          .toList();
    });
  }

  void _toggleFavorite(BuildContext context, PropertyEntity property) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthenticatedState) return;

    final userId = authState.user.uid;
    final isFavorite = _favoriteStatus[property.id] ?? false;

    if (isFavorite) {
      context.read<PropertyBloc>().add(
        RemoveFromFavoritesEvent(userId: userId, propertyId: property.id),
      );
      setState(() => _favoriteStatus[property.id] = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Удалено из избранного')));
    } else {
      context.read<PropertyBloc>().add(
        AddToFavoritesEvent(userId: userId, propertyId: property.id),
      );
      setState(() => _favoriteStatus[property.id] = true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Добавлено в избранное')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthenticatedState) {
          return const Center(child: CircularProgressIndicator());
        }

        return BlocListener<PropertyBloc, PropertyState>(
          listener: (context, state) {
            // Кешируем список ТОЛЬКО если это AllPropertiesLoadedState
            if (state is AllPropertiesLoadedState) {
              setState(() {
                _allProperties = state.properties;
                _filterProperties();
              });
              // Проверяем статус избранного
              for (var property in state.properties) {
                context.read<PropertyBloc>().add(
                  IsFavoriteEvent(
                    userId: authState.user.uid,
                    propertyId: property.id,
                  ),
                );
              }
            } else if (state is IsFavoriteState) {
              setState(() {
                _favoriteStatus[state.propertyId] = state.isFavorite;
              });
            }
          },
          child: BlocBuilder<PropertyBloc, PropertyState>(
            builder: (context, propertyState) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Поиск объявлений',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 24),

                    // Поле поиска
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Найти объявление...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: _searchController.clear,
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),

                    const SizedBox(height: 24),

                    // Содержимое - используем кешированные данные
                    if (propertyState is PropertyLoadingState &&
                        _allProperties.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else if (_filteredProperties.isEmpty &&
                        _allProperties.isNotEmpty)
                      // Поиск не дал результатов
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 80,
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'По вашему запросу ничего не найдено',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_allProperties.isEmpty)
                      // Нет данных вообще
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Column(
                            children: [
                              Icon(
                                Icons.home_outlined,
                                size: 80,
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Объявлений не найдено',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (propertyState is PropertyErrorState)
                      // Ошибка при загрузке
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
                              onPressed: _loadAllProperties,
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      )
                    else
                      // Нормальный список
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredProperties.length,
                        itemBuilder: (context, index) {
                          final property = _filteredProperties[index];
                          final isFavorite =
                              _favoriteStatus[property.id] ?? false;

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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'от ${property.ownerName}',
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_outline,
                                          color: isFavorite
                                              ? Colors.red
                                              : Colors.grey,
                                        ),
                                        onPressed: () =>
                                            _toggleFavorite(context, property),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          property.address,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    property.description,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _PropertyInfoChip(
                                          icon: Icons.square_foot_outlined,
                                          label: '${property.area.toInt()} м²',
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
                                          icon: Icons.bathtub_outlined,
                                          label: '${property.bathrooms} ванн.',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '₽ ${(property.price ~/ 1000000)} млн',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                        ),
                                        onPressed: () {
                                          // TODO: Открыть детали объявления
                                        },
                                        child: const Text('Подробнее'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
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
