import 'package:flutter/material.dart';

import '../../domain/entities/diagnostic_record.dart';

class DiagnosticFormPage extends StatefulWidget {
  final DiagnosticRecord? initialRecord;

  const DiagnosticFormPage({
    super.key,
    this.initialRecord,
  });

  @override
  State<DiagnosticFormPage> createState() => _DiagnosticFormPageState();
}

class _DiagnosticFormPageState extends State<DiagnosticFormPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _recommendationController;
  late final TextEditingController _mileageController;
  late final TextEditingController _errorCodeController;

  late DateTime _selectedDate;
  late String _selectedSeverity;
  late String _selectedStatus;

  bool get isEditing => widget.initialRecord != null;

  @override
  void initState() {
    super.initState();

    final record = widget.initialRecord;

    _titleController = TextEditingController(text: record?.title ?? '');
    _descriptionController = TextEditingController(
      text: record?.description ?? '',
    );
    _recommendationController = TextEditingController(
      text: record?.recommendation ?? '',
    );
    _mileageController = TextEditingController(
      text: record?.mileage.toString() ?? '',
    );
    _errorCodeController = TextEditingController(
      text: record?.errorCode ?? '',
    );

    _selectedDate = record?.date ?? DateTime.now();
    _selectedSeverity = record?.severity ?? 'warning';
    _selectedStatus = record?.status ?? 'active';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _recommendationController.dispose();
    _mileageController.dispose();
    _errorCodeController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final recommendation = _recommendationController.text.trim();
    final mileageText = _mileageController.text.trim();
    final errorCode = _errorCodeController.text.trim();

    if (title.length < 2) {
      _showMessage('Введите название проблемы');
      return;
    }

    if (description.length < 2) {
      _showMessage('Введите описание проблемы');
      return;
    }

    final mileage = int.tryParse(mileageText);

    if (mileage == null || mileage < 0) {
      _showMessage('Введите корректный пробег');
      return;
    }

    final oldRecord = widget.initialRecord;

    final record = DiagnosticRecord(
      id: oldRecord?.id ?? '',
      vehicleId: oldRecord?.vehicleId,
      title: title,
      description: description,
      recommendation: recommendation,
      date: _selectedDate,
      mileage: mileage,
      severity: _selectedSeverity,
      status: _selectedStatus,
      errorCode: errorCode.isEmpty ? null : errorCode,
      attachments: oldRecord?.attachments ?? const [],
    );

    Navigator.pop(context, record);
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day.$month.$year';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF101010),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _textField(
                          controller: _titleController,
                          hint: 'Название проблемы',
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          controller: _descriptionController,
                          hint: 'Описание',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          controller: _recommendationController,
                          hint: 'Рекомендация',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          controller: _mileageController,
                          hint: 'Пробег',
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        _textField(
                          controller: _errorCodeController,
                          hint: 'Код ошибки, например P0301',
                        ),
                        const SizedBox(height: 12),
                        _datePicker(),
                        const SizedBox(height: 12),
                        _dropdown(
                          label: 'Важность',
                          value: _selectedSeverity,
                          items: const {
                            'critical': 'Критично',
                            'warning': 'Внимание',
                            'info': 'Инфо',
                          },
                          onChanged: (value) {
                            setState(() {
                              _selectedSeverity = value;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        _dropdown(
                          label: 'Статус',
                          value: _selectedStatus,
                          items: const {
                            'active': 'Активно',
                            'resolved': 'Устранено',
                          },
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value;
                            });
                          },
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2B6BFF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _save,
                            child: Text(
                              isEditing
                                  ? 'Сохранить изменения'
                                  : 'Добавить запись',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1C2230),
            Color(0xFF13294E),
          ],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
          ),
          Expanded(
            child: Text(
              isEditing ? 'Редактирование' : 'Новая диагностика',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF171717),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _datePicker() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020, 1, 1),
          lastDate: DateTime(2035, 12, 31),
        );

        if (picked != null) {
          setState(() {
            _selectedDate = picked;
          });
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month,
              color: Colors.white70,
            ),
            const SizedBox(width: 10),
            Text(
              _formatDate(_selectedDate),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required Map<String, String> items,
    required Function(String value) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: const Color(0xFF171717),
          isExpanded: true,
          iconEnabledColor: Colors.white,
          style: const TextStyle(color: Colors.white),
          items: items.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text('$label: ${entry.value}'),
            );
          }).toList(),
          onChanged: (newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
      ),
    );
  }
}