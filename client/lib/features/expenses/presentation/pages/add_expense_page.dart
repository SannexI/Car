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
  final odometerController = TextEditingController();

  bool get isEditing => widget.initialEntry != null;

  final List<String> fuelTypes = [
    'АИ-92 - Бензин',
    'АИ-95 - Бензин',
    'АИ-98 - Бензин',
    'АИ-100 - Бензин',
    'ДТ - Дизельное топливо',
    'Газ',
  ];

  final List<String> serviceTypes = [
    'Замена масла',
    'Замена фильтра(ов)',
    'Диагностика',
    'Шиномонтаж',
    'Технические элементы',
    'Свой вариант',
  ];

  final List<String> otherTypes = [
    'Мойка',
    'Парковка',
    'Штраф',
    'Импульсивная покупка',
    'Свой вариант',
  ];

  @override
  void initState() {
    super.initState();

    final entry = widget.initialEntry;
    if (entry == null) return;

    selectedCategory = entry.category;

    if (entry.category == 'fuel') {
      final normalizedFuelType = _normalizeFuelType(entry.fuelType);

      selectedFuelType = normalizedFuelType;
      fuelTypeController.text = normalizedFuelType ?? entry.fuelType ?? '';

      if (entry.liters != null) {
        litersController.text = _formatInputNumber(entry.liters!);
      }

      if (entry.distanceKm != null) {
        distanceKmController.text = entry.distanceKm.toString();
      }

      descriptionController.text = _extractFuelNote(entry);
    } else {
      if (entry.category == 'service') {
        selectedServiceType =
            serviceTypes.contains(entry.title) ? entry.title : 'Свой вариант';
      } else if (entry.category == 'other') {
        selectedOtherType =
            otherTypes.contains(entry.title) ? entry.title : 'Свой вариант';
      }

      titleController.text = entry.title;
      descriptionController.text = entry.description ?? '';

      if (entry.odometer != null) {
        odometerController.text = entry.odometer.toString();
      }
    }

    amountController.text = _formatInputNumber(entry.amount);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    fuelTypeController.dispose();
    litersController.dispose();
    distanceKmController.dispose();
    odometerController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    String finalTitle = '';
    String? finalFuelType;

    if (selectedCategory == 'fuel') {
      finalTitle = 'Заправка';
      finalFuelType = selectedFuelType;
    } else if (selectedCategory == 'service') {
      finalTitle = selectedServiceType == 'Свой вариант'
          ? titleController.text.trim()
          : selectedServiceType ?? '';
    } else {
      finalTitle = selectedOtherType == 'Свой вариант'
          ? titleController.text.trim()
          : selectedOtherType ?? '';
    }

    final amount = _parseDouble(amountController.text);

    if (amount == null || amount <= 0) {
      _showMessage('Введите корректную стоимость');
      return;
    }

    if (finalTitle.isEmpty && selectedCategory != 'fuel') {
      _showMessage('Укажите название расхода');
      return;
    }

    if (selectedCategory == 'fuel' &&
        (finalFuelType == null || finalFuelType.isEmpty)) {
      _showMessage('Выберите тип топлива');
      return;
    }

    final distanceKmText = distanceKmController.text.trim();
    final odometerText = odometerController.text.trim();

    final int? distanceKm =
        selectedCategory == 'fuel' && distanceKmText.isNotEmpty
            ? int.tryParse(distanceKmText)
            : null;

    final int? odometer =
        selectedCategory != 'fuel' && odometerText.isNotEmpty
            ? int.tryParse(odometerText)
            : null;

    if (selectedCategory == 'fuel' &&
        distanceKmText.isNotEmpty &&
        (distanceKm == null || distanceKm < 0)) {
      _showMessage('Введите корректный пробег с последней заправки');
      return;
    }

    if (selectedCategory != 'fuel' &&
        odometerText.isNotEmpty &&
        (odometer == null || odometer <= 0)) {
      _showMessage('Введите корректный пробег на момент ТО');
      return;
    }

    double? litersValue;
    String? description;

    if (selectedCategory == 'fuel') {
      litersValue = _parseDouble(litersController.text);

      if (litersValue == null || litersValue <= 0) {
        _showMessage('Введите корректный литраж');
        return;
      }

      final note = descriptionController.text.trim();
      final baseDesc = '$finalFuelType (${_formatNumber(litersValue)} л)';

      description = note.isEmpty ? baseDesc : '$baseDesc • $note';
    } else {
      final note = descriptionController.text.trim();
      description = note.isEmpty ? null : note;
    }

    final entry = ExpenseEntry(
      id: widget.initialEntry?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      category: selectedCategory,
      title: finalTitle,
      amount: amount,
      date: widget.initialEntry?.date ?? DateTime.now(),
      description: description,
      odometer: odometer,
      distanceKm: distanceKm,
      liters: litersValue,
      fuelType: finalFuelType,
    );

    Navigator.pop(context, entry);
  }

  double? _parseDouble(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  String _formatInputNumber(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
  }

  String _formatNumber(double value) {
    return value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String? _normalizeFuelType(String? value) {
    final rawValue = value?.trim();

    if (rawValue == null || rawValue.isEmpty) {
      return null;
    }

    if (fuelTypes.contains(rawValue)) {
      return rawValue;
    }

    final normalized = rawValue
        .toLowerCase()
        .replaceAll('ё', 'е')
        .replaceAll(RegExp(r'[-,]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (normalized.contains('аи 92')) {
      return 'АИ-92 - Бензин';
    }

    if (normalized.contains('аи 95')) {
      return 'АИ-95 - Бензин';
    }

    if (normalized.contains('аи 98')) {
      return 'АИ-98 - Бензин';
    }

    if (normalized.contains('аи 100')) {
      return 'АИ-100 - Бензин';
    }

    if (normalized.contains('дт') || normalized.contains('дизель')) {
      return 'ДТ - Дизельное топливо';
    }

    if (normalized.contains('газ')) {
      return 'Газ';
    }

    return null;
  }

  String _extractFuelNote(ExpenseEntry entry) {
    final desc = entry.description?.trim() ?? '';

    final rawFuelType = entry.fuelType;
    final normalizedFuelType = _normalizeFuelType(entry.fuelType);

    final possibleBases = <String>[
      if (rawFuelType != null && rawFuelType.isNotEmpty)
        '$rawFuelType (${_formatNumber(entry.liters ?? 0)} л)',
      if (normalizedFuelType != null && normalizedFuelType.isNotEmpty)
        '$normalizedFuelType (${_formatNumber(entry.liters ?? 0)} л)',
    ];

    for (final base in possibleBases) {
      if (desc == base) return '';

      if (desc.startsWith('$base • ')) {
        return desc.substring('$base • '.length);
      }
    }

    return desc;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  String _sectionTitle() {
    if (selectedCategory == 'fuel') return 'Заправка';
    if (selectedCategory == 'service') return 'Техобслуживание';
    if (selectedCategory == 'parts') return 'Запчасти';

    return 'Прочее';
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
                          subtitle: 'Топливо, литры, пробег',
                          isSelected: selectedCategory == 'fuel',
                          onTap: () => _selectCategory('fuel'),
                        ),
                        AddExpenseTypeTile(
                          icon: Icons.build_outlined,
                          title: 'Техобслуживание',
                          subtitle: 'Масло, фильтры, работы',
                          isSelected: selectedCategory == 'service',
                          onTap: () => _selectCategory('service'),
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
            _dropdownField(
              hint: 'Тип топлива',
              value: selectedFuelType,
              items: fuelTypes,
              onChange: (val) => setState(() => selectedFuelType = val),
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
              hint: 'Пробег с последней заправки, км',
              keyboardType: TextInputType.number,
            ),
          ] else if (selectedCategory == 'service') ...[
            _dropdownField(
              hint: 'Что обслуживали?',
              value: selectedServiceType,
              items: serviceTypes,
              onChange: (val) => setState(() => selectedServiceType = val),
            ),
            if (selectedServiceType == 'Свой вариант') ...[
              const SizedBox(height: 10),
              _field(
                controller: titleController,
                hint: 'Название работ',
              ),
            ],
            const SizedBox(height: 10),
            _field(
              controller: odometerController,
              hint: 'Пробег на момент ТО, км',
              keyboardType: TextInputType.number,
            ),
          ] else ...[
            _dropdownField(
              hint: 'Категория расхода',
              value: selectedOtherType,
              items: otherTypes,
              onChange: (val) => setState(() => selectedOtherType = val),
            ),
            if (selectedOtherType == 'Свой вариант') ...[
              const SizedBox(height: 10),
              _field(
                controller: titleController,
                hint: 'Введите название',
              ),
            ],
          ],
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
            hint: 'Заметка / описание',
            maxLines: 2,
          ),
          const SizedBox(height: 18),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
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
        ),
        child: ElevatedButton(
          onPressed: _handleSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
          ),
          child: Text(
            isEditing ? 'Сохранить' : 'Добавить',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 10,
      ),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        gradient: LinearGradient(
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
          SizedBox(width: 10),
          Text(
            isEditing ? 'Редактировать расход' : 'Добавить расход',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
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
      style: const TextStyle(
        color: Colors.white,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Colors.white38,
        ),
        filled: true,
        fillColor: const Color(0xFF101010),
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
    final safeValue = value != null && items.contains(value) ? value : null;

    return DropdownButtonFormField<String>(
      value: safeValue,
      dropdownColor: const Color(0xFF1A1C20),
      style: const TextStyle(
        color: Colors.white,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Colors.white38,
        ),
        filled: true,
        fillColor: const Color(0xFF101010),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: items
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(e),
            ),
          )
          .toList(),
      onChanged: onChange,
    );
  }
}