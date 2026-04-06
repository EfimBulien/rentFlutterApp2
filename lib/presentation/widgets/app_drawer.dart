import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_event.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/bloc/theme_bloc/theme_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/theme_bloc/theme_event.dart';
import 'package:flutter_final_app/presentation/bloc/theme_bloc/theme_state.dart';
import 'package:flutter_final_app/presentation/pages/lease/tenant_leases_page.dart';
import 'package:flutter_final_app/presentation/pages/lease/owner_leases_page.dart';

class AppDrawer extends StatelessWidget {
  final int currentIndex;
  final Function(int) onNavigate;

  const AppDrawer({
    Key? key,
    required this.currentIndex,
    required this.onNavigate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          if (authState is! AuthenticatedState) {
            return const SizedBox();
          }

          final user = authState.user;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // Header с информацией пользователя
              DrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      child: Text(
                        user.displayName?.isNotEmpty ?? false
                            ? user.displayName![0].toUpperCase()
                            : user.email[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.displayName ?? 'Пользователь',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      user.email,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Главная вкладка
              _DrawerTile(
                icon: Icons.home_outlined,
                title: 'Главная',
                isSelected: currentIndex == 0,
                onTap: () {
                  onNavigate(0);
                  Navigator.pop(context);
                },
              ),

              // Мои объявления
              _DrawerTile(
                icon: Icons.apartment_outlined,
                title: 'Мои объявления',
                isSelected: currentIndex == 1,
                onTap: () {
                  onNavigate(1);
                  Navigator.pop(context);
                },
              ),

              // Мои аренды (как арендатор)
              _DrawerTile(
                icon: Icons.assignment_outlined,
                title: 'Мои аренды',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TenantLeasesPage(),
                    ),
                  );
                },
              ),

              // Договоры моих объявлений (как владелец)
              _DrawerTile(
                icon: Icons.description_outlined,
                title: 'Договоры объявлений',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OwnerLeasesPage(),
                    ),
                  );
                },
              ),

              // Избранное
              _DrawerTile(
                icon: Icons.favorite_outline,
                title: 'Избранное',
                isSelected: currentIndex == 2,
                onTap: () {
                  onNavigate(2);
                  Navigator.pop(context);
                },
              ),

              // Профиль
              _DrawerTile(
                icon: Icons.person_outline,
                title: 'Профиль',
                isSelected: currentIndex == 3,
                onTap: () {
                  onNavigate(3);
                  Navigator.pop(context);
                },
              ),

              // Тема
              BlocBuilder<ThemeBloc, ThemeState>(
                builder: (context, themeState) {
                  return _DrawerTile(
                    icon: themeState is DarkThemeState
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    title: themeState is DarkThemeState
                        ? 'Светлая тема'
                        : 'Тёмная тема',
                    onTap: () {
                      context.read<ThemeBloc>().add(const ThemeToggleEvent());
                    },
                  );
                },
              ),

              // Выход
              _DrawerTile(
                icon: Icons.logout_outlined,
                title: 'Выход',
                titleColor: Colors.red,
                iconColor: Colors.red,
                onTap: () {
                  Navigator.pop(context);
                  context.read<AuthBloc>().add(const LogoutEvent());
                },
              ),

              const SizedBox(height: 24),

              // Версия приложения в конце
              Center(
                child: Text(
                  'RealEstate v1.0.0',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;

  const _DrawerTile({
    Key? key,
    required this.icon,
    required this.title,
    this.isSelected = false,
    required this.onTap,
    this.iconColor,
    this.titleColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color:
            iconColor ??
            (isSelected ? Theme.of(context).colorScheme.primary : null),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      onTap: onTap,
    );
  }
}
