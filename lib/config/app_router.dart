import 'package:flutter/material.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';
import 'package:flutter_final_app/presentation/pages/auth/login_page.dart';
import 'package:flutter_final_app/presentation/pages/auth/register_page.dart';
import 'package:flutter_final_app/presentation/pages/home/home_page.dart';
import 'package:flutter_final_app/presentation/pages/profile/edit_profile_page.dart';
import 'package:flutter_final_app/presentation/pages/property/manage_property_page.dart';


class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String editProfile = '/edit-profile';
  static const String addProperty = '/add-property';


  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const LoginPage(),
      register: (context) => const RegisterPage(),
      home: (context) => const HomePage(),
      editProfile: (context) => const EditProfilePage(),
      addProperty: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        final propertyToEdit = args is PropertyEntity ? args : null;
        return AddPropertyPage(propertyToEdit: propertyToEdit);
      },
    };
  }

  static Widget getInitialScreen(bool isAuthenticated) {
    return isAuthenticated ? const HomePage() : const LoginPage();
  }

  static void navigateAndReplace(
    BuildContext context,
    String route, {
    Object? arguments,
  }) {
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
  }

  static void navigate(
    BuildContext context,
    String route, {
    Object? arguments,
  }) {
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }

  static void goBack(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  static void goBackWithResult<T>(BuildContext context, T result) {
    Navigator.of(context).pop(result);
  }
}
