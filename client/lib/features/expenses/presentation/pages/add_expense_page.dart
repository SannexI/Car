import 'package:flutter/material.dart';

import '../../domain/entities/expense_entry.dart';
import '../widgets/add_expense_type_tile.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  String selectedCategory = 'fuel';

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final amountController = TextEditingController();
  final fuelTypeController = TextEditingController();
  final litersController = TextEditingController();

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    fuelTypeController.dispose();
    litersController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final amount = double.tryParse(amountController.text.trim().replaceAll(',', '.'));

    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите корректную сумму'),
        ),
      );
      return;
    }

    String title;
    String? description;

    if (selectedCategory == 'fuel') {
      title = 'Заправка';

      final fuelType = fuelTypeController.text.trim();
      final liters = litersController.text.trim();

      if (fuelType.isEmpty || liters.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Для заправки укажи тип топлива и литраж'),
          ),
        );
        return;
      }

      description = '$fuelType ($liters л)';
    } else {
      title = titleController.text.trim();

      if (title.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Заполните название'),
          ),
        );
        return;
      }

      description = descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim();
    }

    final entry = ExpenseEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      category: selectedCategory,
      title: title,
      amount: amount,
      date: DateTime.now(),
      description: description,
    );

    Navigator.pop(context, entry);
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
                        const Text(
                          'Добавить:',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        AddExpenseTypeTile(
                          icon: Icons.local_gas_station_outlined,
                          title: 'Заправка',
                          subtitle: 'Бензин, стоимость, литры',
                          isSelected: selectedCategory == 'fuel',
                          onTap: () => setState(() => selectedCategory = 'fuel'),
                        ),
                        AddExpenseTypeTile(
                          icon: Icons.build_outlined,
                          title: 'Техобслуживание',
                          subtitle: 'Масло, жидкости, фильтры и их стоимость',
                          isSelected: selectedCategory == 'service',
                          onTap: () => setState(() => selectedCategory = 'service'),
                        ),
                        AddExpenseTypeTile(
                          icon: Icons.car_repair_outlined,
                          title: 'Запчасти',
                          subtitle: 'Наименование запчасти и её стоимость',
                          isSelected: selectedCategory == 'parts',
                          onTap: () => setState(() => selectedCategory = 'parts'),
                        ),
                        AddExpenseTypeTile(
                          icon: Icons.more_horiz_rounded,
                          title: 'Прочее',
                          subtitle: 'Мойка, парковка и т.д.',
                          isSelected: selectedCategory == 'other',
                          onTap: () => setState(() => selectedCategory = 'other'),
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
          const Expanded(
            child: Text(
              'Добавить расход',
              style: TextStyle(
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
              hint: 'Тип топлива',
            ),
            const SizedBox(height: 10),
            _field(
              controller: litersController,
              hint: 'Литраж',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            _field(
              controller: amountController,
              hint: 'Стоимость',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ] else ...[
            _field(
              controller: titleController,
              hint: selectedCategory == 'service'
                  ? 'Что делали?'
                  : selectedCategory == 'parts'
                      ? 'Какая запчасть?'
                      : 'Название расхода',
            ),
            const SizedBox(height: 10),
            _field(
              controller: descriptionController,
              hint: 'Детали / описание',
            ),
            const SizedBox(height: 10),
            _field(
              controller: amountController,
              hint: 'Стоимость',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                child: const Text(
                  'Добавить',
                  style: TextStyle(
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
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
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
}