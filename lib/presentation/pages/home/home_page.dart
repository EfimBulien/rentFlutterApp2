import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/widgets/app_drawer.dart';
import 'package:flutter_final_app/presentation/pages/home/dashboard_page.dart';
import 'package:flutter_final_app/presentation/pages/home/listings_page.dart';
import 'package:flutter_final_app/presentation/pages/home/favorites_page.dart';
import 'package:flutter_final_app/presentation/pages/profile/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  late final List<Widget> _pages = [
    const DashboardPage(),
    const ListingsPage(),
    const FavoritesPage(),
    const ProfilePage(),
  ];

  late final List<String> _titles = [
    'RealEstate',
    'Мои объявления',
    'Избранное',
    'Профиль',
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
        child: _pages[_currentIndex],
      ),
    );
  }
}
