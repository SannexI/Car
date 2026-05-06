import 'package:client/shared/widgets/drawer/app_drawer.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../garage/presentation/pages/garage_page.dart';
import '../../domain/entities/calendar_event.dart';
import '../state/calendar_controller.dart';
import '../widgets/calendar_event_list.dart';
import '../widgets/calendar_grid.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final CalendarController _controller = CalendarController();

  @override
  void initState() {
    super.initState();
    _controller.loadCalendar();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0D0D0D),
          drawer: const AppDrawer(),
          bottomNavigationBar: AppBottomBar(
            currentIndex: 0,
            onGarageTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const GaragePage()),
              );
            },
            onAiTap: () {},
            onExpensesTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ExpensesPage()),
              );
            },
          ),
          body: SafeArea(
            child: Builder(
              builder: (scaffoldContext) {
                return _buildBody(scaffoldContext);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext scaffoldContext) {
    if (_controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_controller.errorMessage != null) {
      return Center(
        child: Text(
          _controller.errorMessage!,
          style: const TextStyle(color: Colors.redAccent),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF101010),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            _buildHeader(scaffoldContext),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMonthSelector(),
                    const SizedBox(height: 12),
                    _buildCalendarFilters(),
                    const SizedBox(height: 12),
                    Expanded(
                      flex: 6,
                      child: CalendarGrid(
                        focusedMonth: _controller.focusedMonth,
                        selectedDate: _controller.selectedDate,
                        onDateTap: _controller.selectDate,
                        markerColors: _controller.markerColorsOnDay,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'События на выбранную дату:',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      flex: 2,
                      child: CalendarEventList(
                        events: _controller.eventsForSelectedDay,
                        onEventTap: _showEditMarkSheet,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext scaffoldContext) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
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
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Scaffold.of(scaffoldContext).openDrawer();
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.menu,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Календарь',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _showAddMarkSheet,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      children: [
        _monthArrowButton(
          icon: Icons.chevron_left,
          onTap: _controller.previousMonth,
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            _controller.focusedMonthLabel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _monthArrowButton(
          icon: Icons.chevron_right,
          onTap: _controller.nextMonth,
        ),
      ],
    );
  }

  Widget _monthArrowButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildCalendarFilters() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: CalendarFilter.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = CalendarFilter.values[index];
          final isSelected = _controller.selectedFilter == filter;

          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _controller.selectFilter(filter),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF2B6BFF)
                    : const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF2B6BFF)
                      : Colors.white.withOpacity(0.08),
                ),
              ),
              child: Text(
                filter.title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAddMarkSheet() async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    DateTime selectedDate = _controller.selectedDate;
    String selectedColorHex = '#2B6BFF';

    const availableColors = [
      '#2B6BFF',
      '#4A4DFF',
      '#20C997',
      '#FFC107',
      '#FF5252',
    ];

    final result = await showModalBottomSheet<_NewCalendarMark>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171717),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                18,
                18,
                18,
                MediaQuery.of(context).viewInsets.bottom + 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Новая метка',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sheetTextField(
                    controller: titleController,
                    hint: 'Название',
                  ),
                  const SizedBox(height: 10),
                  _sheetTextField(
                    controller: descriptionController,
                    hint: 'Описание',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020, 1, 1),
                        lastDate: DateTime(2035, 12, 31),
                      );

                      if (picked != null) {
                        setModalState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF101010),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${selectedDate.day}.${selectedDate.month}.${selectedDate.year}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Цвет метки',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: availableColors.map((colorHex) {
                      final isSelected = selectedColorHex == colorHex;

                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            selectedColorHex = colorHex;
                          });
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: _parseColor(colorHex),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2B6BFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        final title = titleController.text.trim();

                        if (title.isEmpty) {
                          return;
                        }

                        Navigator.pop(
                          sheetContext,
                          _NewCalendarMark(
                            title: title,
                            description: descriptionController.text.trim(),
                            date: selectedDate,
                            colorHex: selectedColorHex,
                          ),
                        );
                      },
                      child: const Text(
                        'Добавить',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();

    if (result != null) {
      _controller.addCustomEvent(
        title: result.title,
        description: result.description,
        date: result.date,
        colorHex: result.colorHex,
      );
    }
  }

  Future<void> _showEditMarkSheet(CalendarEvent event) async {
    final titleController = TextEditingController(text: event.title);
    final descriptionController = TextEditingController(
      text: event.description,
    );

    DateTime selectedDate = event.date;
    String selectedColorHex = event.colorHex;

    const availableColors = [
      '#2B6BFF',
      '#4A4DFF',
      '#20C997',
      '#FFC107',
      '#FF5252',
    ];

    final result = await showModalBottomSheet<_EditedCalendarMark>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171717),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                18,
                18,
                18,
                MediaQuery.of(context).viewInsets.bottom + 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Редактировать событие',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sheetTextField(
                    controller: titleController,
                    hint: 'Название',
                  ),
                  const SizedBox(height: 10),
                  _sheetTextField(
                    controller: descriptionController,
                    hint: 'Описание',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020, 1, 1),
                        lastDate: DateTime(2035, 12, 31),
                      );

                      if (picked != null) {
                        setModalState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF101010),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${selectedDate.day}.${selectedDate.month}.${selectedDate.year}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Цвет метки',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: availableColors.map((colorHex) {
                      final isSelected = selectedColorHex == colorHex;

                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            selectedColorHex = colorHex;
                          });
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: _parseColor(colorHex),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFFF5252),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(
                                sheetContext,
                                _EditedCalendarMark.delete(event.id),
                              );
                            },
                            child: const Text(
                              'Удалить',
                              style: TextStyle(
                                color: Color(0xFFFF5252),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2B6BFF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              final title = titleController.text.trim();

                              if (title.isEmpty) {
                                return;
                              }

                              Navigator.pop(
                                sheetContext,
                                _EditedCalendarMark.save(
                                  id: event.id,
                                  title: title,
                                  description:
                                      descriptionController.text.trim(),
                                  date: selectedDate,
                                  colorHex: selectedColorHex,
                                ),
                              );
                            },
                            child: const Text(
                              'Сохранить',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();

    if (result == null) {
      return;
    }

    if (result.shouldDelete) {
      _controller.deleteCustomEvent(result.id);
      return;
    }

    _controller.updateCustomEvent(
      id: result.id,
      title: result.title,
      description: result.description,
      date: result.date,
      colorHex: result.colorHex,
    );
  }

  Widget _sheetTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF101010),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      var value = hex.trim().replaceAll('#', '');

      if (value.startsWith('0x')) {
        value = value.substring(2);
      }

      if (value.length == 6) {
        value = 'FF$value';
      }

      return Color(int.parse(value, radix: 16));
    } catch (_) {
      return const Color(0xFF4A4DFF);
    }
  }
}

class _NewCalendarMark {
  final String title;
  final String description;
  final DateTime date;
  final String colorHex;

  const _NewCalendarMark({
    required this.title,
    required this.description,
    required this.date,
    required this.colorHex,
  });
}

class _EditedCalendarMark {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String colorHex;
  final bool shouldDelete;

  const _EditedCalendarMark._({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.colorHex,
    required this.shouldDelete,
  });

  factory _EditedCalendarMark.save({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required String colorHex,
  }) {
    return _EditedCalendarMark._(
      id: id,
      title: title,
      description: description,
      date: date,
      colorHex: colorHex,
      shouldDelete: false,
    );
  }

  factory _EditedCalendarMark.delete(String id) {
    return _EditedCalendarMark._(
      id: id,
      title: '',
      description: '',
      date: DateTime.now(),
      colorHex: '#2B6BFF',
      shouldDelete: true,
    );
  }
}