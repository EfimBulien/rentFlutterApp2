import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/dashboard_bloc/dashboard_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/dashboard_bloc/dashboard_event.dart';
import 'package:flutter_final_app/presentation/bloc/dashboard_bloc/dashboard_state.dart';
import 'package:flutter_final_app/presentation/pages/property/property_detail_page.dart';
import 'package:flutter_final_app/presentation/widgets/property_image.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late TextEditingController _searchController;
  String _selectedPropertyType = 'all';
  String _sortBy = 'newest'; // newest, oldest, cheapest, expensive
  double? _minPrice;
  double? _maxPrice;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    context.read<DashboardBloc>().add(const LoadAllPropertiesEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DashboardBloc, DashboardState>(
      listener: (context, state) {
        if (state is DashboardPropertiesLoadedState &&
            state.favoriteActionPropertyId != null) {
          if (state.addedToFavorites) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Объявление добавлено в избранное'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Объявление удалено из избранного'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }
      },
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<DashboardBloc>().add(const RefreshAllPropertiesEvent());
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RealEstate',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Поиск объявлений...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (_) {
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _showFilterBottomSheet,
                    icon: const Icon(Icons.filter_list),
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              BlocBuilder<DashboardBloc, DashboardState>(
                builder: (context, state) {
                  if (state is DashboardLoadingState) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  } else if (state is DashboardPropertiesLoadedState) {
                    var filtered = state.properties
                        .where(
                          (p) {
                            final query = _searchController.text.toLowerCase();
                            return p.title.toLowerCase().contains(query) ||
                                p.address.toLowerCase().contains(query) ||
                                p.description.toLowerCase().contains(query);
                          },
                        )
                        .toList();

                    // Фильтрация по типу недвижимости
                    if (_selectedPropertyType != 'all') {
                      filtered = filtered
                          .where((p) => p.propertyType == _selectedPropertyType)
                          .toList();
                    }

                    // Фильтрация по цене
                    if (_minPrice != null) {
                      filtered = filtered
                          .where((p) => p.price >= _minPrice!)
                          .toList();
                    }
                    if (_maxPrice != null) {
                      filtered = filtered
                          .where((p) => p.price <= _maxPrice!)
                          .toList();
                    }

                    // Сортировка
                    switch (_sortBy) {
                      case 'newest':
                        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
                        break;
                      case 'oldest':
                        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
                        break;
                      case 'cheapest':
                        filtered.sort((a, b) => a.price.compareTo(b.price));
                        break;
                      case 'expensive':
                        filtered.sort((a, b) => b.price.compareTo(a.price));
                        break;
                    }

                    if (filtered.isEmpty) {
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
                              'По вашему запросу ничего не найдено',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final property = filtered[index];
                        final isFavorite =
                            state.favoriteStatus[property.id] ?? false;

                        return _PropertyCard(
                          property: property,
                          isFavorite: isFavorite,
                          onFavoriteToggle: () {
                            if (isFavorite) {
                              context.read<DashboardBloc>().add(
                                RemovePropertyFromFavoritesEvent(property.id),
                              );
                            } else {
                              context.read<DashboardBloc>().add(
                                AddPropertyToFavoritesEvent(property.id),
                              );
                            }
                          },
                        );
                      },
                    );
                  } else if (state is DashboardEmptyState) {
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
                            'Объявлений не найдено',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    );
                  } else if (state is DashboardErrorState) {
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
                              context.read<DashboardBloc>().add(
                                const LoadAllPropertiesEvent(),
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
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                constraints: const BoxConstraints(maxHeight: 600),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Фильтры',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Тип недвижимости
                      Text(
                        'Тип недвижимости',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedPropertyType,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('Все')),
                          DropdownMenuItem(
                            value: 'apartment',
                            child: Text('Квартира'),
                          ),
                          DropdownMenuItem(
                            value: 'house',
                            child: Text('Дом'),
                          ),
                          DropdownMenuItem(
                            value: 'villa',
                            child: Text('Вилла'),
                          ),
                          DropdownMenuItem(
                            value: 'commercial',
                            child: Text('Коммерческое'),
                          ),
                        ],
                        onChanged: (value) {
                          setModalState(() {
                            _selectedPropertyType = value ?? 'all';
                          });
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Цена
                      Text(
                        'Цена',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'От',
                                labelText: 'Мин. цена',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onChanged: (value) {
                                setModalState(() {
                                  _minPrice = value.isEmpty
                                      ? null
                                      : double.tryParse(value);
                                });
                              },
                              controller: TextEditingController(
                                text: _minPrice?.toStringAsFixed(0) ?? '',
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'До',
                                labelText: 'Макс. цена',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onChanged: (value) {
                                setModalState(() {
                                  _maxPrice = value.isEmpty
                                      ? null
                                      : double.tryParse(value);
                                });
                              },
                              controller: TextEditingController(
                                text: _maxPrice?.toStringAsFixed(0) ?? '',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Сортировка
                      Text(
                        'Сортировка',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _sortBy,
                        items: const [
                          DropdownMenuItem(
                            value: 'newest',
                            child: Text('Сначала новые'),
                          ),
                          DropdownMenuItem(
                            value: 'oldest',
                            child: Text('Сначала старые'),
                          ),
                          DropdownMenuItem(
                            value: 'cheapest',
                            child: Text('Сначала дешёвые'),
                          ),
                          DropdownMenuItem(
                            value: 'expensive',
                            child: Text('Сначала дорогие'),
                          ),
                        ],
                        onChanged: (value) {
                          setModalState(() {
                            _sortBy = value ?? 'newest';
                          });
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Кнопки
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setModalState(() {
                                  _selectedPropertyType = 'all';
                                  _sortBy = 'newest';
                                  _minPrice = null;
                                  _maxPrice = null;
                                  _searchController.clear();
                                });
                              },
                              child: const Text('Сбросить'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {});
                                Navigator.pop(context);
                              },
                              child: const Text('Применить'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _PropertyCard extends StatelessWidget {
  final dynamic property;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const _PropertyCard({
    required this.property,
    required this.isFavorite,
    required this.onFavoriteToggle,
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

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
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
                    ),
                    // Кнопка избранного
                    IconButton(
                      onPressed: onFavoriteToggle,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                      ),
                      color: isFavorite ? Colors.red : null,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Text(
                  property.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),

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
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PropertyDetailPage(property: property),
                          ),
                        );
                      },
                      child: const Text('Подробнее'),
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
