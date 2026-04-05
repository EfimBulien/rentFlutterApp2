import 'package:flutter_final_app/core/constants/app_constants.dart';

class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email обязателен';
    }
    if (!RegExp(AppConstants.emailPattern).hasMatch(value)) {
      return AppConstants.invalidEmail;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Пароль обязателен';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return AppConstants.weakPassword;
    }
    return null;
  }

  static String? validatePasswordConfirm(String? password, String? confirm) {
    if (confirm == null || confirm.isEmpty) {
      return 'Подтверждение пароля обязательно';
    }
    if (password != confirm) {
      return AppConstants.passwordMismatch;
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Имя обязательно';
    }
    if (value.length < 2) {
      return 'Имя должно содержать не менее 2 символов';
    }
    return null;
  }

  static String? validatePropertyTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Название обязательно';
    }
    if (value.length < 5) {
      return 'Название должно содержать не менее 5 символов';
    }
    return null;
  }

  static String? validatePropertyDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'Описание обязательно';
    }
    if (value.length < 10) {
      return 'Описание должно содержать не менее 10 символов';
    }
    return null;
  }

  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Адрес обязателен';
    }
    if (value.length < 5) {
      return 'Адрес должен содержать не менее 5 символов';
    }
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.isEmpty) {
      return 'Цена обязательна';
    }
    final price = double.tryParse(value);
    if (price == null || price <= 0) {
      return 'Введите корректную цену';
    }
    return null;
  }

  static String? validateArea(String? value) {
    if (value == null || value.isEmpty) {
      return 'Площадь обязательна';
    }
    final area = double.tryParse(value);
    if (area == null || area <= 0) {
      return 'Введите корректную площадь';
    }
    return null;
  }

  static String? validateRooms(String? value) {
    if (value == null || value.isEmpty) {
      return 'Количество комнат обязательно';
    }
    final rooms = int.tryParse(value);
    if (rooms == null || rooms < 1) {
      return 'Введите корректное количество комнат';
    }
    return null;
  }

  static String? validateBathrooms(String? value) {
    if (value == null || value.isEmpty) {
      return 'Количество ванных обязательно';
    }
    final bathrooms = int.tryParse(value);
    if (bathrooms == null || bathrooms < 1) {
      return 'Введите корректное количество ванных';
    }
    return null;
  }
}
