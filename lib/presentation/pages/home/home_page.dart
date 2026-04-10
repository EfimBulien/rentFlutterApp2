import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/bloc/dashboard_bloc/dashboard_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/listings_bloc/listings_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/favorites_bloc/favorites_bloc.dart';
import 'package:flutter_final_app/presentation/pages/dashboard/dashboard_page.dart';
import 'package:flutter_final_app/presentation/pages/listings/listings_page.dart';
import 'package:flutter_final_app/presentation/pages/favorites/favorites_page.dart';
import 'package:flutter_final_app/presentation/pages/profile/profile_page.dart';
import 'package:flutter_final_app/presentation/widgets/app_drawer.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  late final List<String> _titles = [
    /// TODO можно ипользовать из констант приложения
    'RealEstate',
    'Мои объявления',
    'Избранное',
    'Профиль',
  ];

  late final List<IconData> _icons = [
    Icons.home,
    Icons.apartment,
    Icons.favorite,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_currentIndex]), elevation: 0),
      drawer: AppDrawer(
        currentIndex: _currentIndex,
        onNavigate: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is UnauthenticatedState) {
            Navigator.of(context).pushReplacementNamed('/login');
          } else if (state is AuthErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: _buildPage(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: List.generate(
          4,
          (index) => BottomNavigationBarItem(
            icon: Icon(_icons[index]),
            label: _titles[index],
          ),
        ),
      ),
    );
  }

  Widget _buildPage() {
    switch (_currentIndex) {
      case 0:
        return BlocProvider<DashboardBloc>.value(
          value: context.read<DashboardBloc>(),
          child: const DashboardPage(),
        );
      case 1:
        return BlocProvider<ListingsBloc>.value(
          value: context.read<ListingsBloc>(),
          child: const ListingsPage(),
        );
      case 2:
        return BlocProvider<FavoritesBloc>.value(
          value: context.read<FavoritesBloc>(),
          child: const FavoritesPage(),
        );
      case 3:
        return const ProfilePage();
      default:
        return const DashboardPage();
    }
  }
}
