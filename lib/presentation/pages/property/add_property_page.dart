import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/config/app_router.dart';
import 'package:flutter_final_app/core/utils/validators.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_event.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_state.dart';
import 'package:flutter_final_app/presentation/bloc/listings_bloc/listings_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/listings_bloc/listings_event.dart';
import 'package:flutter_final_app/presentation/widgets/custom_text_field.dart';

class AddPropertyPage extends StatefulWidget {
  final PropertyEntity? propertyToEdit;

  const AddPropertyPage({Key? key, this.propertyToEdit}) : super(key: key);

  @override
  State<AddPropertyPage> createState() => _AddPropertyPageState();
}

class _AddPropertyPageState extends State<AddPropertyPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _addressController;
  late TextEditingController _priceController;
  late TextEditingController _areaController;
  late TextEditingController _roomsController;
  late TextEditingController _bathroomsController;
  String _selectedPropertyType = 'apartment';

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _addressController = TextEditingController();
    _priceController = TextEditingController();
    _areaController = TextEditingController();
    _roomsController = TextEditingController();
    _bathroomsController = TextEditingController();

    if (widget.propertyToEdit != null) {
      _initializeEditForm();
    }
  }

  void _initializeEditForm() {
    final property = widget.propertyToEdit!;
    _titleController.text = property.title;
    _descriptionController.text = property.description;
    _addressController.text = property.address;
    _priceController.text = property.price.toString();
    _areaController.text = property.area.toString();
    _roomsController.text = property.rooms.toString();
    _bathroomsController.text = property.bathrooms.toString();
    _selectedPropertyType = property.propertyType;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.propertyToEdit != null
              ? 'Редактирование объекта'
              : 'Добавить объект',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => AppRouter.goBack(context),
        ),
      ),
      body: BlocListener<PropertyBloc, PropertyState>(
        listener: (context, state) {
          if (state is PropertyCreatedState || state is PropertyUpdatedState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state is PropertyCreatedState
                      ? 'Объект успешно добавлен'
                      : 'Объект успешно обновлен',
                ),
                backgroundColor: Colors.green,
              ),
            );
            // Перезагружаем список свойств перед возвратом
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                final authState = context.read<AuthBloc>().state;
                if (authState is AuthenticatedState) {
                  context.read<PropertyBloc>().add(
                    GetMyPropertiesEvent(userId: authState.user.uid),
                  );
                  context.read<ListingsBloc>().add(
                    const RefreshUserPropertiesEvent(),
                  );
                }
                // Возвращаемся на предыдущую страницу
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (mounted) {
                    AppRouter.goBack(context);
                  }
                });
              }
            });
          } else if (state is PropertyErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<PropertyBloc, PropertyState>(
          builder: (context, propertyState) {
            return BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                if (authState is! AuthenticatedState) {
                  return const Center(child: CircularProgressIndicator());
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Основная информация
                        Text(
                          'Основная информация',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          controller: _titleController,
                          label: 'Название объекта',
                          hint: 'Красивая квартира в центре',
                          validator: Validators.validatePropertyTitle,
                          prefixIcon: const Icon(Icons.home_outlined),
                        ),
                        const SizedBox(height: 24),

                        CustomTextField(
                          controller: _descriptionController,
                          label: 'Описание',
                          hint: 'Подробное описание свойства',
                          maxLines: 4,
                          validator: Validators.validatePropertyDescription,
                          prefixIcon: const Icon(Icons.description_outlined),
                        ),
                        const SizedBox(height: 24),

                        CustomTextField(
                          controller: _addressController,
                          label: 'Адрес',
                          hint: 'Улица, дом, номер квартиры',
                          validator: Validators.validateAddress,
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                        const SizedBox(height: 24),

                        // Тип недвижимости
                        Text(
                          'Тип недвижимости',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedPropertyType,
                          items: const [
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
                              child: Text('Коммерческое помещение'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(
                              () =>
                                  _selectedPropertyType = value ?? 'apartment',
                            );
                          },
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Детали
                        Text(
                          'Детали',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          controller: _priceController,
                          label: 'Цена (руб)',
                          hint: '1000000',
                          keyboardType: TextInputType.number,
                          validator: Validators.validatePrice,
                          prefixIcon: const Icon(Icons.attach_money_outlined),
                        ),
                        const SizedBox(height: 24),

                        CustomTextField(
                          controller: _areaController,
                          label: 'Площадь (м²)',
                          hint: '100',
                          keyboardType: TextInputType.number,
                          validator: Validators.validateArea,
                          prefixIcon: const Icon(Icons.square_foot_outlined),
                        ),
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: _roomsController,
                                label: 'Комнаты',
                                hint: '2',
                                keyboardType: TextInputType.number,
                                validator: Validators.validateRooms,
                                prefixIcon: const Icon(
                                  Icons.meeting_room_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomTextField(
                                controller: _bathroomsController,
                                label: 'Ванные',
                                hint: '1',
                                keyboardType: TextInputType.number,
                                validator: Validators.validateBathrooms,
                                prefixIcon: const Icon(Icons.bathroom_outlined),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Кнопки действий
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: propertyState is PropertyLoadingState
                                ? null
                                : () => _submitForm(
                                    context,
                                    authState.user.uid,
                                    authState.user.displayName ?? 'User',
                                  ),
                            child: propertyState is PropertyLoadingState
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    widget.propertyToEdit != null
                                        ? 'Обновить объект'
                                        : 'Добавить объект',
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: propertyState is PropertyLoadingState
                                ? null
                                : () => AppRouter.goBack(context),
                            child: const Text('Отмена'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _submitForm(BuildContext context, String userId, String userName) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final now = DateTime.now();
    final isCreating = widget.propertyToEdit == null;
    final createdAt = widget.propertyToEdit?.createdAt ?? now;

    final property = PropertyEntity(
      id: widget.propertyToEdit?.id ?? '',
      ownerId: userId,
      ownerName: userName,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      address: _addressController.text.trim(),
      price: double.parse(_priceController.text),
      area: double.parse(_areaController.text),
      rooms: int.parse(_roomsController.text),
      bathrooms: int.parse(_bathroomsController.text),
      propertyType: _selectedPropertyType,
      isActive: true,
      createdAt: createdAt,
      // При создании updatedAt = null, при редактировании updatedAt = now
      updatedAt: isCreating ? null : now,
    );

    if (!isCreating) {
      context.read<PropertyBloc>().add(UpdatePropertyEvent(property: property));
    } else {
      context.read<PropertyBloc>().add(CreatePropertyEvent(property: property));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    _areaController.dispose();
    _roomsController.dispose();
    _bathroomsController.dispose();
    super.dispose();
  }
}
