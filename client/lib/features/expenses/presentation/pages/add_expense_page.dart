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

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final amount = double.tryParse(amountController.text.trim());

    if (titleController.text.trim().isEmpty || amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните обязательные поля')),
      );
      return;
    }

    final entry = ExpenseEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      category: selectedCategory,
      title: titleController.text.trim(),
      amount: amount,
      date: DateTime.now(),
      description: descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim(),
    );

    Navigator.pop(context, entry);
  }

  String _titleByCategory() {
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

  String _hintByCategory() {
    switch (selectedCategory) {
      case 'fuel':
        return 'Например: АИ-92 (34 литра)';
      case 'service':
        return 'Например: Замена масла';
      case 'parts':
        return 'Например: Генератор';
      default:
        return 'Например: Мойка / парковка';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Добавить'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              children: [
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
                  subtitle: 'Автомойка и т.д.',
                  isSelected: selectedCategory == 'other',
                  onTap: () => setState(() => selectedCategory = 'other'),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _titleByCategory(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: _hintByCategory(),
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: const Color(0xFF111111),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Стоимость',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: const Color(0xFF111111),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descriptionController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Описание',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: const Color(0xFF111111),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _handleSubmit,
                          child: const Text('Добавить'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}