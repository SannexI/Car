import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/units/app_unit_formatter.dart';
import '../../../../core/units/app_unit_system_controller.dart';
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
        litersController.text = AppUnitFormatter.volumeValueLiters(
          entry.liters!,
        );
      }

      if (entry.distanceKm != null) {
        distanceKmController.text = AppUnitFormatter.odometerValueKm(
          entry.distanceKm!,
        );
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
        odometerController.text = AppUnitFormatter.odometerValueKm(
          entry.odometer!,
        );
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
            ? AppUnitFormatter.parseDistanceInputToKm(distanceKmText)
            : null;

    final int? odometer =
        selectedCategory != 'fuel' && odometerText.isNotEmpty
            ? AppUnitFormatter.parseDistanceInputToKm(odometerText)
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
      litersValue = AppUnitFormatter.parseVolumeInputToLiters(
        litersController.text,
      );

      if (litersValue == null || litersValue <= 0) {
        _showMessage('Введите корректный объём топлива');
        return;
      }

      final note = descriptionController.text.trim();
      final baseDesc =
          '$finalFuelType (${AppUnitFormatter.volumeLiters(litersValue)})';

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
    return double.tryParse(
      value.trim().replaceAll(' ', '').replaceAll(',', '.'),
    );
  }

  String _formatInputNumber(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toString();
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

  if (normalized == '92' ||
      normalized.contains('92') ||
      normalized.contains('аи 92')) {
    return 'АИ-92 - Бензин';
  }

  if (normalized == '95' ||
      normalized.contains('95') ||
      normalized.contains('аи 95')) {
    return 'АИ-95 - Бензин';
  }

  if (normalized == '98' ||
      normalized.contains('98') ||
      normalized.contains('аи 98')) {
    return 'АИ-98 - Бензин';
  }

  if (normalized == '100' ||
      normalized.contains('100') ||
      normalized.contains('аи 100')) {
    return 'АИ-100 - Бензин';
  }

  if (normalized == 'дт' ||
      normalized.contains('дт') ||
      normalized.contains('дизель')) {
    return 'ДТ - Дизельное топливо';
  }

  if (normalized.contains('газ')) {
    return 'Газ';
  }

    return null;
  }

  String _extractFuelNote(ExpenseEntry entry) {
    final description = entry.description?.trim();

    if (description == null || description.isEmpty) {
      return '';
    }

    final separatorIndex = description.indexOf('•');

    if (separatorIndex == -1) {
      return '';
    }

    return description.substring(separatorIndex + 1).trim();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppUnitSystemController.instance,
      builder: (context, _) {
        final theme = Theme.of(context);

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                decoration: BoxDecoration(
                  color: _panelColor(context),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _buildHeader(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTypeSelector(),
                            const SizedBox(height: 16),
                            _buildCategoryFields(),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _handleSubmit,
                                    style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.darkBlueButton,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                child: Text(
                                  isEditing
                                      ? 'Сохранить изменения'
                                      : 'Добавить расход',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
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
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.headerStart,
            AppColors.headerEnd,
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
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      children: [
        AddExpenseTypeTile(
          icon: Icons.local_gas_station_outlined,
          title: 'Заправка',
          subtitle: 'Топливо, объём, пробег',
          isSelected: selectedCategory == 'fuel',
          onTap: () {
            setState(() {
              selectedCategory = 'fuel';
            });
          },
        ),
        AddExpenseTypeTile(
          icon: Icons.build_outlined,
          title: 'Сервис',
          subtitle: 'ТО, ремонт, диагностика',
          isSelected: selectedCategory == 'service',
          onTap: () {
            setState(() {
              selectedCategory = 'service';
            });
          },
        ),
        AddExpenseTypeTile(
          icon: Icons.receipt_long_outlined,
          title: 'Прочее',
          subtitle: 'Мойка, парковка, штрафы',
          isSelected: selectedCategory == 'other',
          onTap: () {
            setState(() {
              selectedCategory = 'other';
            });
          },
        ),
      ],
    );
  }

  Widget _buildCategoryFields() {
    if (selectedCategory == 'fuel') {
      return Column(
        children: [
          _dropDownBox(
            title: 'Тип топлива',
            value: selectedFuelType,
            hint: 'Выберите топливо',
            items: fuelTypes,
            onChanged: (value) {
              setState(() {
                selectedFuelType = value;
                fuelTypeController.text = value ?? '';
              });
            },
          ),
          const SizedBox(height: 10),
          _textField(
            controller: litersController,
            hint: 'Объём, ${AppUnitFormatter.volumeUnitLabel()}',
            icon: Icons.local_gas_station_outlined,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
          const SizedBox(height: 10),
          _textField(
            controller: distanceKmController,
            hint: 'Пробег с последней заправки, ${AppUnitFormatter.distanceUnitLabel()}',
            icon: Icons.speed_outlined,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
          const SizedBox(height: 10),
          _textField(
            controller: amountController,
            hint: 'Стоимость, ₽',
            icon: Icons.payments_outlined,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
          const SizedBox(height: 10),
          _textField(
            controller: descriptionController,
            hint: 'Заметка',
            icon: Icons.notes_outlined,
            maxLines: 3,
          ),
        ],
      );
    }

    final isService = selectedCategory == 'service';

    return Column(
      children: [
        _dropDownBox(
          title: isService ? 'Тип работы' : 'Тип расхода',
          value: isService ? selectedServiceType : selectedOtherType,
          hint: isService ? 'Выберите работу' : 'Выберите расход',
          items: isService ? serviceTypes : otherTypes,
          onChanged: (value) {
            setState(() {
              if (isService) {
                selectedServiceType = value;

                if (value != 'Свой вариант') {
                  titleController.text = value ?? '';
                } else {
                  titleController.clear();
                }
              } else {
                selectedOtherType = value;

                if (value != 'Свой вариант') {
                  titleController.text = value ?? '';
                } else {
                  titleController.clear();
                }
              }
            });
          },
        ),
        const SizedBox(height: 10),
        if ((isService && selectedServiceType == 'Свой вариант') ||
            (!isService && selectedOtherType == 'Свой вариант'))
          Column(
            children: [
              _textField(
                controller: titleController,
                hint: 'Название',
                icon: Icons.title_outlined,
              ),
              const SizedBox(height: 10),
            ],
          ),
        _textField(
          controller: odometerController,
          hint: 'Пробег на момент события, ${AppUnitFormatter.distanceUnitLabel()}',
          icon: Icons.speed_outlined,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
        ),
        const SizedBox(height: 10),
        _textField(
          controller: amountController,
          hint: 'Стоимость, ₽',
          icon: Icons.payments_outlined,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
        ),
        const SizedBox(height: 10),
        _textField(
          controller: descriptionController,
          hint: 'Описание',
          icon: Icons.notes_outlined,
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _dropDownBox({
    required String title,
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: isDark ? AppColors.darkCard : Colors.white,
          iconEnabledColor: colors.onSurface,
          hint: Text(
            hint,
            style: TextStyle(
              color: colors.onSurface.withOpacity(0.45),
              fontWeight: FontWeight.w600,
            ),
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: TextStyle(
        color: colors.onSurface,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: colors.onSurface.withOpacity(0.45),
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 10),
          child: Icon(
            icon,
            color: colors.onSurface.withOpacity(0.48),
            size: 21,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 44,
        ),
        filled: true,
        fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 17,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: colors.primary,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  Color _panelColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return isDark ? AppColors.darkPanel : AppColors.lightPanel;
  }
}