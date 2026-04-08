import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/favorites_bloc/favorites_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/favorites_bloc/favorites_event.dart';
import 'package:flutter_final_app/presentation/bloc/favorites_bloc/favorites_state.dart';
import 'package:flutter_final_app/presentation/widgets/property_image.dart';
import 'package:flutter_final_app/presentation/pages/property/property_detail_page.dart';

/// Страница избранных объявлений
/// Использует отдельный FavoritesBloc для управления состоянием
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({Key? key}) : super(key: key);

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    // Загружаем избранные объявления при открытии страницы
    context.read<FavoritesBloc>().add(const LoadFavoritesEvent());
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<FavoritesBloc>().add(const RefreshFavoritesEvent());
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок
            Text('Избранное', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 32),

            // Содержимое в зависимости от состояния
            BlocListener<FavoritesBloc, FavoritesState>(
              listener: (context, state) {
                // Показываем уведомление об удалении из избранного
                if (state is RemovedFromFavoritesState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Объявление удалено из избранного'),
                    ),
                  );
                }
              },
              child: BlocBuilder<FavoritesBloc, FavoritesState>(
                builder: (context, state) {
                  if (state is FavoritesLoadingState) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  } else if (state is FavoritesLoadedState) {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.favoriteProperties.length,
                      itemBuilder: (context, index) {
                        final property = state.favoriteProperties[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    PropertyDetailPage(property: property),
                              ),
                            );
                          },
                          child: _FavoritePropertyCard(
                            property: property,
                            onRemove: () {
                              context.read<FavoritesBloc>().add(
                                RemoveFromFavoritesEvent(property.id),
                              );
                            },
                          ),
                        );
                      },
                    );
                  } else if (state is FavoritesEmptyState) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 80,
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Избранных объявлений нет',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Добавляйте понравившиеся объявления\nв избранное для быстрого доступа',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    );
                  } else if (state is FavoritesErrorState) {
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
                              context.read<FavoritesBloc>().add(
                                const RefreshFavoritesEvent(),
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
}

/// Карточка избранного объявления
class _FavoritePropertyCard extends StatelessWidget {
  final dynamic property;
  final VoidCallback onRemove;

  const _FavoritePropertyCard({required this.property, required this.onRemove});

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
            child: PropertyImage(
              propertyType: property.propertyType,
              height: 200,
              width: double.infinity,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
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

                // Цена
                Text(
                  '${property.price.toStringAsFixed(0)} ₽',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // void _showRemoveConfirmation(BuildContext context, VoidCallback onRemove) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Удалить из избранного?'),
  //       content: const Text(
  //         'Это объявление будет удалено из вашего списка избранных.',
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Отмена'),
  //         ),
  //         ElevatedButton(
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Theme.of(context).colorScheme.error,
  //           ),
  //           onPressed: () {
  //             Navigator.pop(context);
  //             onRemove();
  //           },
  //           child: const Text('Удалить'),
  //         ),
  //       ],
  //     ),
  //   );
  // }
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
