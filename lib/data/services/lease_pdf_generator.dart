import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_final_app/domain/entities/lease_entity.dart';

/// Сервис для генерации PDF договоров аренды с поддержкой кириллицы
/// Самостоятельно загружает все данные из Firestore
class LeasePdfGenerator {
  pw.Font? _regularFont;
  pw.Font? _boldFont;

  /// Загрузка шрифтов с поддержкой кириллицы
  Future<void> _loadFonts() async {
    if (_regularFont != null) return;

    final regularData = await rootBundle.load('assets/fonts/roboto.ttf');
    _regularFont = pw.Font.ttf(regularData);
    _boldFont = pw.Font.ttf(regularData);
  }

  /// Получение displayName пользователя по ID из Firestore
  Future<String> _getUserDisplayName(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        return (data['displayName'] as String?) ?? 
               (data['email'] as String?) ?? 
               'Пользователь';
      }
      return 'Пользователь';
    } catch (e) {
      return 'Пользователь';
    }
  }

  /// Получение данных объекта недвижимости по ID из Firestore
  Future<Map<String, dynamic>> _getPropertyData(String propertyId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('properties')
          .doc(propertyId)
          .get();
      
      if (doc.exists && doc.data() != null) {
        return doc.data()!;
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  /// Безопасное получение строки из map
  String _getString(Map<String, dynamic> data, String key, {String defaultValue = 'Не указано'}) {
    return (data[key] as String?) ?? defaultValue;
  }

  /// Безопасное получение числа из map
  double _getDouble(Map<String, dynamic> data, String key, {double defaultValue = 0.0}) {
    final value = data[key];
    if (value == null) return defaultValue;
    if (value is num) return value.toDouble();
    return defaultValue;
  }

  /// Безопасное получение целого числа из map
  int _getInt(Map<String, dynamic> data, String key, {int defaultValue = 0}) {
    final value = data[key];
    if (value == null) return defaultValue;
    if (value is num) return value.toInt();
    return defaultValue;
  }

  Future<Uint8List> generateLeasePdf({
    required LeaseEntity lease,
  }) async {
    await _loadFonts();

    // Используем displayName из lease entity, если они реальные
    // Если там fallback-значения ("Арендатор", "Арендодатель", "Пользователь") — загружаем из Firestore
    final fallbackValues = {'Арендатор', 'Арендодатель', 'Пользователь', 'Не указано'};

    String tenantName;
    if (lease.tenantDisplayName != null && 
        lease.tenantDisplayName!.isNotEmpty && 
        !fallbackValues.contains(lease.tenantDisplayName)) {
      tenantName = lease.tenantDisplayName!;
    } else {
      tenantName = await _getUserDisplayName(lease.tenantId);
    }

    String ownerName;
    if (lease.ownerDisplayName != null && 
        lease.ownerDisplayName!.isNotEmpty && 
        !fallbackValues.contains(lease.ownerDisplayName)) {
      ownerName = lease.ownerDisplayName!;
    } else {
      // Если tenantId == ownerId, используем имя арендатора
      if (lease.tenantId == lease.ownerId) {
        ownerName = tenantName;
      } else {
        ownerName = await _getUserDisplayName(lease.ownerId);
      }
    }

    // Загружаем данные объекта недвижимости
    final propertyData = await _getPropertyData(lease.propertyId);

    final title = _getString(propertyData, 'title', defaultValue: 'Объект');
    final address = _getString(propertyData, 'address', defaultValue: 'Не указано');
    final description = _getString(propertyData, 'description', defaultValue: 'Не указано');
    final propertyType = _getString(propertyData, 'propertyType', defaultValue: 'apartment');
    final area = _getDouble(propertyData, 'area');
    final rooms = _getInt(propertyData, 'rooms');
    final bathrooms = _getInt(propertyData, 'bathrooms');

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _buildHeader(),
          pw.SizedBox(height: 20),
          _buildContractInfo(
            lease, 
            title, 
            address, 
            description,
            propertyType,
            area,
            rooms,
            bathrooms,
            tenantName, 
            ownerName,
          ),
          pw.SizedBox(height: 20),
          _buildTermsAndConditions(lease),
          pw.SizedBox(height: 30),
          _buildSignatures(lease, tenantName, ownerName),
          pw.SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'ДОГОВОР АРЕНДЫ',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
            font: _boldFont,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          'Договор аренды недвижимого имущества',
          style: pw.TextStyle(
            fontSize: 14,
            color: PdfColors.grey700,
            font: _regularFont,
          ),
        ),
        pw.Divider(),
      ],
    );
  }

  pw.Widget _buildContractInfo(
    LeaseEntity lease,
    String title,
    String address,
    String description,
    String propertyType,
    double area,
    int rooms,
    int bathrooms,
    String tenantFullName,
    String ownerFullName,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          '1. ИНФОРМАЦИЯ О ДОГОВОРЕ',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            font: _boldFont,
          ),
        ),
        pw.SizedBox(height: 10),
        _buildInfoRow('Дата создания:', _formatDate(lease.createdAt)),
        _buildInfoRow(
          'Дата начала аренды:',
          _formatDate(lease.startDate),
        ),
        _buildInfoRow('Дата окончания:', _formatDate(lease.endDate)),
        _buildInfoRow(
          'Статус договора:',
          _getStatusText(lease.status),
        ),
        pw.SizedBox(height: 15),
        pw.Text(
          '2. СТОРОНЫ ДОГОВОРА',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            font: _boldFont,
          ),
        ),
        pw.SizedBox(height: 10),
        _buildInfoRow('Арендодатель:', ownerFullName),
        _buildInfoRow('Арендатор:', tenantFullName),
        pw.SizedBox(height: 15),
        pw.Text(
          '3. ОБЪЕКТ АРЕНДЫ',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            font: _boldFont,
          ),
        ),
        pw.SizedBox(height: 10),
        _buildInfoRow('Название:', title),
        _buildInfoRow('Адрес:', address),
        _buildInfoRow('Тип недвижимости:', _getPropertyTypeText(propertyType)),
        _buildInfoRow('Площадь:', '${area.toStringAsFixed(1)} м²'),
        _buildInfoRow('Комнат:', rooms.toString()),
        _buildInfoRow('Ванных:', bathrooms.toString()),
      ],
    );
  }

  pw.Widget _buildTermsAndConditions(LeaseEntity lease) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          '4. УСЛОВИЯ АРЕНДЫ',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            font: _boldFont,
          ),
        ),
        pw.SizedBox(height: 10),
        _buildInfoRow(
          'Общая стоимость:',
          '${lease.totalPrice.toStringAsFixed(2)} ₽',
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          '5. ДОПОЛНИТЕЛЬНЫЕ УСЛОВИЯ',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            font: _boldFont,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          lease.notes ?? 'Дополнительные условия не указаны',
          style: pw.TextStyle(fontSize: 12, font: _regularFont),
        ),
      ],
    );
  }

  pw.Widget _buildSignatures(
    LeaseEntity lease,
    String tenantFullName,
    String ownerFullName,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(),
        pw.SizedBox(height: 10),
        pw.Text(
          'ПОДПИСИ СТОРОН',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            font: _boldFont,
          ),
        ),
        pw.SizedBox(height: 30),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Арендодатель:', style: pw.TextStyle(font: _regularFont)),
                pw.SizedBox(height: 30),
                pw.Text('___________________', style: pw.TextStyle(font: _regularFont)),
                pw.SizedBox(height: 5),
                pw.Text(ownerFullName, style: pw.TextStyle(font: _regularFont)),
                pw.SizedBox(height: 5),
                pw.Text(
                  'Дата: ${_formatDate(lease.createdAt)}',
                  style: pw.TextStyle(fontSize: 10, font: _regularFont),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Арендатор:', style: pw.TextStyle(font: _regularFont)),
                pw.SizedBox(height: 30),
                pw.Text('___________________', style: pw.TextStyle(font: _regularFont)),
                pw.SizedBox(height: 5),
                pw.Text(tenantFullName, style: pw.TextStyle(font: _regularFont)),
                pw.SizedBox(height: 5),
                pw.Text(
                  'Дата: ${_formatDate(lease.createdAt)}',
                  style: pw.TextStyle(fontSize: 10, font: _regularFont),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.Text(
          'Документ сгенерирован автоматически',
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
            fontStyle: pw.FontStyle.italic,
            font: _regularFont,
          ),
          textAlign: pw.TextAlign.center,
        ),
        pw.Text(
          'Дата генерации: ${_formatDate(DateTime.now())}',
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
            fontStyle: pw.FontStyle.italic,
            font: _regularFont,
          ),
          textAlign: pw.TextAlign.center,
        ),
      ],
    );
  }

  pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 150,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                font: _boldFont,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(fontSize: 12, font: _regularFont),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
      'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year} г.';
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'На рассмотрении';
      case 'accepted':
        return 'Принят';
      case 'rejected':
        return 'Отклонен';
      case 'terminated':
        return 'Завершен';
      default:
        return 'Неизвестно';
    }
  }

  String _getPropertyTypeText(String type) {
    switch (type) {
      case 'apartment':
        return 'Квартира';
      case 'house':
        return 'Дом';
      case 'villa':
        return 'Вилла';
      case 'commercial':
        return 'Коммерческое помещение';
      default:
        return 'Другое';
    }
  }
}
