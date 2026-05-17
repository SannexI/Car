import 'package:flutter/material.dart';

import '../../domain/entities/expense_entry.dart';
import '../widgets/add_expense_type_tile.dart';

class AddExpensePage extends StatefulWidget {
  final ExpenseEntry? initialEntry;

  const AddExpensePage({
    super.key,
    this.initialEntry,
  });

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  String selectedCategory = 'fuel';
  String? selectedFuelType;
  String? selectedServiceType;
  String? selectedOtherType;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final amountController = TextEditingController();
  final fuelTypeController = TextEditingController();
  final litersController = TextEditingController();
  final distanceKmController = TextEditingController();

  bool get isEditing => widget.initialEntry != null;

  @override
  void initState() {
    super.initState();

    final entry = widget.initialEntry;

    if (entry == null) return;

    selectedCategory = entry.category;

    if (entry.category != 'fuel') {
      titleController.text = entry.title;
      descriptionController.text = entry.description ?? '';
    } else {
      fuelTypeController.text = entry.fuelType ?? '';

      if (entry.liters != null) {
        litersController.text = _formatInputNumber(entry.liters!);
      }

      descriptionController.text = _extractFuelNote(entry);
    }

    amountController.text = _formatInputNumber(entry.amount);

    if (entry.distanceKm != null) {
      distanceKmController.text = entry.distanceKm.toString();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    fuelTypeController.dispose();
    litersController.dispose();
    distanceKmController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final amount = _parseDouble(amountController.text);

    if (amount == null || amount <= 0) {
      _showMessage('Введите корректную стоимость');
      return;
    }

    final distanceKmText = distanceKmController.text.trim();
    final distanceKm =
        distanceKmText.isEmpty ? null : int.tryParse(distanceKmText);

    if (distanceKmText.isNotEmpty && (distanceKm == null || distanceKm < 0)) {
      _showMessage('Введите корректный пробег');
      return;
    }

    const fuelTypes = [
      'АИ-92 - Бензин',
      'АИ-95 - Бензин',
      'АИ-100 - Бензин',
      'ДТ - дизельное Топливо',
      'Газ',
    ];

    const serviceTypes = [
      'Замена масла',
      'Замена фильтра(ов)',
      'Диагностика',
      'Шиномонтаж',
      'Технические элементы (Ходовая, Электрическая, Электронная, Двигатель)'
    ];

    const otherTypes = [
      'Мойка',
      'Парковка',
      'Штраф',
      'Прочее',
      'Импульсивная покупка'
    ];

    String title;
    String? description;
    double? litersValue;
    String? fuelTypeValue;

    if (selectedCategory == 'fuel') {
      title = 'Заправка';

      final fuelType = fuelTypeController.text.trim();
      final litersText = litersController.text.trim();
      final note = descriptionController.text.trim();

      if (fuelType.isEmpty) {
        _showMessage('Укажите тип топлива');
        return;
      }

      litersValue = _parseDouble(litersText);

      if (litersValue == null || litersValue <= 0) {
        _showMessage('Введите корректный литраж');
        return;
      }

      fuelTypeValue = fuelType;

      final baseDescription = '$fuelType (${_formatNumber(litersValue)} л)';
      description = note.isEmpty ? baseDescription : '$baseDescription • $note';
    } else {
      title = titleController.text.trim();

      if (title.isEmpty) {
        _showMessage('Заполните название');
        return;
      }

      final note = descriptionController.text.trim();
      description = note.isEmpty ? null : note;
    }

    final entry = ExpenseEntry(
      id: widget.initialEntry?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      category: selectedCategory,
      title: title,
      amount: amount,
      date: widget.initialEntry?.date ?? DateTime.now(),
      description: description,
      odometer: widget.initialEntry?.odometer,
      distanceKm: distanceKm,
      liters: litersValue,
      fuelType: fuelTypeValue,
    );

    Navigator.pop(context, entry);
  }

  double? _parseDouble(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  String _formatInputNumber(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  String _formatNumber(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _extractFuelNote(ExpenseEntry entry) {
    final description = entry.description?.trim();

    if (description == null || description.isEmpty) {
      return '';
    }

    final fuelType = entry.fuelType?.trim();
    final liters = entry.liters;

    if (fuelType == null || fuelType.isEmpty || liters == null) {
      return description;
    }

    final baseDescription = '$fuelType (${_formatNumber(liters)} л)';

    if (description == baseDescription) {
      return '';
    }

    final prefix = '$baseDescription • ';

    if (description.startsWith(prefix)) {
      return description.substring(prefix.length);
    }

    return description;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  String _sectionTitle() {
    switch (selectedCategory) {
      case 'fuel':
        return 'Заправка';
      case 'service':
        return 'Техобслуживание';
      case 'parts':
        return 'Запчасти';
      default:
        return 'Прочее';
    }
  }

  String _titleHint() {
    switch (selectedCategory) {
      case 'service':
        return 'Что делали?';
      case 'parts':
        return 'Какая запчасть?';
      default:
        return 'Название расхода';
    }
  }

  String _descriptionHint() {
    switch (selectedCategory) {
      case 'fuel':
        return 'Заметка, например: полный бак / АЗС / город';
      case 'service':
        return 'Детали работ';
      case 'parts':
        return 'Детали / артикул / магазин';
      default:
        return 'Детали / описание';
    }
  }

  void _selectCategory(String category) {
    setState(() {
      selectedCategory = category;
    });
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
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Редактировать:' : 'Добавить:',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        AddExpenseTypeTile(
                          icon: Icons.local_gas_station_outlined,
                          title: 'Заправка',
                          subtitle: 'Топливо, стоимость, литры, пробег',
                          isSelected: selectedCategory == 'fuel',
                          onTap: () => _selectCategory('fuel'),
                        ),
                        AddExpenseTypeTile(
                          icon: Icons.build_outlined,
                          title: 'Техобслуживание',
                          subtitle: 'Масло, жидкости, фильтры и стоимость',
                          isSelected: selectedCategory == 'service',
                          onTap: () => _selectCategory('service'),
                        ),
                        AddExpenseTypeTile(
                          icon: Icons.car_repair_outlined,
                          title: 'Запчасти',
                          subtitle: 'Наименование запчасти и её стоимость',
                          isSelected: selectedCategory == 'parts',
                          onTap: () => _selectCategory('parts'),
                        ),
                        AddExpenseTypeTile(
                          icon: Icons.more_horiz_rounded,
                          title: 'Прочее',
                          subtitle: 'Мойка, парковка и т.д.',
                          isSelected: selectedCategory == 'other',
                          onTap: () => _selectCategory('other'),
                        ),
                        const SizedBox(height: 14),
                        _buildFormCard(),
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
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 16, 16, 16),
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
              isEditing ? 'Редактировать расход' : 'Добавить расход',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C20),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _sectionTitle(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          if (selectedCategory == 'fuel') ...[
            _field(
              controller: fuelTypeController,
              hint: 'Тип топлива, например: АИ-95',
            ),
            const SizedBox(height: 10),
            _field(
              controller: litersController,
              hint: 'Литраж',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 10),
            _field(
              controller: distanceKmController,
              hint: 'Добавить пробег, км',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            _field(
              controller: amountController,
              hint: 'Стоимость',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 10),
            _field(
              controller: descriptionController,
              hint: _descriptionHint(),
              maxLines: 2,
            ),
          ] else ...[
            _field(
              controller: titleController,
              hint: _titleHint(),
            ),
            const SizedBox(height: 10),
            _field(
              controller: descriptionController,
              hint: _descriptionHint(),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            _field(
              controller: distanceKmController,
              hint: 'Добавить пробег, км',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            _field(
              controller: amountController,
              hint: 'Стоимость',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1A1F6C),
                    Color(0xFF2D3CFF),
                    Color(0xFF1A1F6C),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2D3CFF).withOpacity(0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  isEditing ? 'Сохранить' : 'Добавить',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF101010),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dropdownField({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChange,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: const Color(0xFF1A1C20),
      iconEnabledColor: Colors.white54,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF101010),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      style: const TextStyle(color: Colors.white),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChange,
    );
  }
}