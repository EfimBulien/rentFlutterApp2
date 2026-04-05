import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/config/app_router.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_event.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthenticatedState) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = state.user;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar и основная информация
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        user.displayName?.isNotEmpty ?? false
                            ? user.displayName![0].toUpperCase()
                            : user.email[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.displayName ?? 'Пользователь',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user.email,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Информация профиля
              Text(
                'Основная информация',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Имя'),
                      subtitle: Text(user.displayName ?? 'Не указано'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email'),
                      subtitle: Text(user.email),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        user.emailVerified
                            ? Icons.verified_outlined
                            : Icons.cancel_outlined,
                        color: user.emailVerified ? Colors.green : Colors.red,
                      ),
                      title: const Text('Статус email'),
                      subtitle: Text(
                        user.emailVerified ? 'Подтвержден' : 'Не подтвержден',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Действия
              if (!user.emailVerified)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<AuthBloc>().add(
                        const SendEmailVerificationEvent(),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Письмо подтверждения отправлено на вашу почту',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    icon: const Icon(Icons.mail_outline),
                    label: const Text('Отправить письмо подтверждения'),
                  ),
                ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    AppRouter.navigate(context, AppRouter.editProfile);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Редактировать профиль'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
