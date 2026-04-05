import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/core/utils/validators.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_event.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/widgets/custom_text_field.dart';
import 'package:flutter_final_app/config/app_router.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  final _formKey = GlobalKey<FormState>();
  bool _showingSuccessMessage = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _initializeForm();
  }

  void _initializeForm() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthenticatedState) {
      _nameController.text = authState.user.displayName ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Редактирование профиля'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => AppRouter.goBack(context),
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoadingState) {
            _showingSuccessMessage = false;
          } else if (state is AuthenticatedState && !_showingSuccessMessage) {
            // Profile was successfully updated
            _showingSuccessMessage = true;
            final newName = _nameController.text.trim();
            if (newName == state.user.displayName) {
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Профиль успешно обновлен'),
                  backgroundColor: Colors.green,
                ),
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  AppRouter.goBack(context);
                }
              });
            }
          } else if (state is AuthErrorState) {
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
            _showingSuccessMessage = false;
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is! AuthenticatedState) {
              return const Center(child: CircularProgressIndicator());
            }

            final user = state.user;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Аватар
                    Center(
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          user.displayName?.isNotEmpty ?? false
                              ? user.displayName![0].toUpperCase()
                              : user.email[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Основная информация
                    Text(
                      'Основная информация',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),

                    const SizedBox(height: 16),

                    // Email (только для чтения)
                    CustomTextField(
                      controller: TextEditingController(text: user.email),
                      label: 'Email',
                      enabled: false,
                      readOnly: true,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),

                    const SizedBox(height: 24),

                    // Имя (редактируемое)
                    CustomTextField(
                      controller: _nameController,
                      label: 'Полное имя',
                      hint: 'Введите ваше имя',
                      validator: Validators.validateName,
                      prefixIcon: const Icon(Icons.person_outlined),
                    ),

                    const SizedBox(height: 32),

                    // Статус email
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              user.emailVerified
                                  ? Icons.verified_outlined
                                  : Icons.cancel_outlined,
                              color: user.emailVerified
                                  ? Colors.green
                                  : Colors.red,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Статус email',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user.emailVerified
                                        ? 'Email подтвержден'
                                        : 'Email не подтвержден',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Кнопки действий
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: state is AuthLoadingState
                            ? null
                            : _saveProfile,
                        child: state is AuthLoadingState
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Сохранить изменения'),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: state is AuthLoadingState
                            ? null
                            : () => AppRouter.goBack(context),
                        child: const Text('Отмена'),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Информация
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Theme.of(context).colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Информация',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '• Email не может быть изменен\n'
                            '• Для смены email создайте новый аккаунт\n'
                            '• Email подтверждение требуется один раз',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newName = _nameController.text.trim();
    final authState = context.read<AuthBloc>().state;

    if (authState is AuthenticatedState) {
      if (newName == authState.user.displayName) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Никаких изменений не было сделано')),
        );
        return;
      }

      // Dispatch UpdateProfileEvent
      context.read<AuthBloc>().add(UpdateProfileEvent(displayName: newName));

      // Listen for state changes to show success/error
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Сохранение изменений...')));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
