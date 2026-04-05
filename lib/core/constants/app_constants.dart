class AppConstants {
  static const String appName = 'RealEstate';
  static const String appVersion = '1.0.0';

  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

  static const int minPasswordLength = 8;

  static const String invalidEmail = 'Некорректный формат email';
  static const String weakPassword = 'Пароль должен быть не менее 8 символов';
  static const String passwordMismatch = 'Пароли не совпадают';
  static const String emailAlreadyInUse = 'Email уже зарегистрирован';
  static const String wrongPassword = 'Неверный пароль';
  static const String userNotFound = 'Пользователь не найден';
  static const String networkError = 'Ошибка сети';
  static const String unknownError = 'Неизвестная ошибка';

  static const String registrationSuccess = 'Регистрация успешна';
  static const String loginSuccess = 'Вы успешно вошли';
  static const String logoutSuccess = 'Вы вышли из аккаунта';
  static const String emailVerificationSent =
      'Письмо подтверждения отправлено на вашу почту';
  static const String emailVerified = 'Email подтвержден';
}
