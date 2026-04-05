import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_event.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_state.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({Key? key}) : super(key: key);

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthenticatedState) {
      context.read<PropertyBloc>().add(
        GetFavoritesEvent(userId: authState.user.uid),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PropertyBloc, PropertyState>(
      listener: (context, state) {
        if (state is PropertyAddedToFavoritesState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Добавлено в избранное'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is PropertyRemovedFromFavoritesState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Удалено из избранного'),
              backgroundColor: Colors.orange,
            ),
          );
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
                      'Избранное',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 24),

                    if (propertyState is PropertyLoadingState)
                      const Center(child: CircularProgressIndicator())
                    else if (propertyState is FavoritesLoadedState)
                      if (propertyState.properties.isEmpty)
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.favorite_outline,
                                size: 80,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Добавьте объекты в избранное',
                                style:
                                    Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Сохраняйте интересующие вас объекты,'
                                ' чтобы быстро к ним вернуться',
                                textAlign: TextAlign.center,
                                style:
                                    Theme.of(context).textTheme.bodyMedium,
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
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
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
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                property.ownerName,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.favorite,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            context
                                                .read<PropertyBloc>()
                                                .add(
                                                  RemoveFromFavoritesEvent(
                                                    userId:
                                                        authState.user.uid,
                                                    propertyId: property.id,
                                                  ),
                                                );
                                            _loadFavorites();
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      property.address,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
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
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              ),
                                        ),
                                        Text(
                                          '${property.area} м² • ${property.rooms} комн.',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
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
                              color: Theme.of(context)
                                  .colorScheme
                                  .error
                                  .withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Ошибка при загрузке',
                              style:
                                  Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _loadFavorites,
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
                              Icons.favorite_outline,
                              size: 80,
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Добавьте объекты в избранное',
                              style:
                                  Theme.of(context).textTheme.titleLarge,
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
}