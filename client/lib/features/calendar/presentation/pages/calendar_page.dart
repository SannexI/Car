import 'package:client/shared/widgets/drawer/app_drawer.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../garage/presentation/pages/garage_page.dart';
import '../../domain/entities/calendar_event.dart';
import '../state/calendar_controller.dart';
import '../widgets/calendar_event_list.dart';
import '../widgets/calendar_grid.dart';
import '../../../../shared/events/app_refresh_bus.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final CalendarController _controller = CalendarController();

  StreamSubscription<void>? _calendarChangedSubscription;
  int _handledCalendarRevision = 0;

  static const String _customOption = 'Свой вариант';

  static const Map<String, String> _eventTypeLabels = {
    'custom_service': 'ТО',
    'custom_document': 'Документы',
    'custom': 'Своя метка',
  };

  @override
  void initState() {
    super.initState();

    _handledCalendarRevision = AppRefreshBus.calendarRevision;
    _controller.loadCalendar();

    _calendarChangedSubscription =
    AppRefreshBus.calendarChangedStream.listen((_) {
      _handleCalendarChanged();
    });
  }

  @override
  void dispose() {
    _calendarChangedSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _handleCalendarChanged() {
    if(!mounted) {
      return;
    }
    if (_handledCalendarRevision == AppRefreshBus.calendarRevision) {
      return;
    }
    _handledCalendarRevision = AppRefreshBus.calendarRevision;

    _controller.loadCalendar();
  }

  List<String> _templatesForType(String type) {
    switch (type) {
      case 'custom_service':
        return const [
          'Замена масла',
          'Замена фильтра(ов)',
          'Диагностика',
          'Шиномонтаж',
          'Тормоза',
          'Подвеска',
          _customOption,
        ];

      case 'custom_document':
        return const [
          'ОСАГО',
          'КАСКО',
          'Техосмотр',
          'Налог',
          'Штраф',
          _customOption,
        ];

      case 'custom':
      default:
        return const [
          'Напоминание',
          'Встреча',
          'Покупка',
          'Другое',
          _customOption,
        ];
    }
  }

  Map<String, String> _templateItemsForType(String type) {
    final templates = _templatesForType(type);

    return {
      for (final template in templates) template: template,
    };
  }

  bool _canEditEvent(CalendarEvent event) {
    final type = event.type.toLowerCase().trim();

    return type == 'custom' ||
        type == 'custom_service' ||
        type == 'custom_document' ||
        type == 'custom_label' ||
        type == 'label' ||
        type == 'my' ||
        type == 'personal';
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
    if (_controller.isInitialLoading) {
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
            _buildMonthLoadingIndicator(),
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.03, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey(
                            '${_controller.focusedMonth.year}-'
                            '${_controller.focusedMonth.month}',
                          ),
                          child: CalendarGrid(
                            focusedMonth: _controller.focusedMonth,
                            selectedDate: _controller.selectedDate,
                            onDateTap: _controller.selectDate,
                            markerColors: _controller.markerColorsOnDay,
                          ),
                        ),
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: KeyedSubtree(
                          key: ValueKey(
                            '${_controller.selectedDate.year}-'
                            '${_controller.selectedDate.month}-'
                            '${_controller.selectedDate.day}-'
                            '${_controller.eventsForSelectedDay.length}',
                          ),
                          child: CalendarEventList(
                            events: _controller.eventsForSelectedDay,
                            onEventTap: _showEditMarkSheet,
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
    );
  }

  Widget _buildMonthLoadingIndicator() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: _controller.isMonthLoading ? 3 : 0,
      curve: Curves.easeOut,
      child: _controller.isMonthLoading
          ? const LinearProgressIndicator(
              minHeight: 3,
              backgroundColor: Colors.transparent,
              color: Color(0xFF2B6BFF),
            )
          : const SizedBox.shrink(),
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
          onTap: _controller.canGoToPreviousMonth
              ? _controller.previousMonth
              : null,
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Container(
            key: ValueKey(_controller.focusedMonthLabel),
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
        ),
        const SizedBox(width: 8),
        _monthArrowButton(
          icon: Icons.chevron_right,
          onTap: _controller.canGoToNextMonth ? _controller.nextMonth : null,
        ),
      ],
    );
  }

  Widget _monthArrowButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    final isEnabled = onTap != null;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Opacity(
        opacity: isEnabled ? 1 : 0.35,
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

    String selectedEventType = 'custom_service';
    String selectedTemplate = _templatesForType(selectedEventType).first;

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
                  _dropDownBox(
                    hint: 'Тип события',
                    value: selectedEventType,
                    items: _eventTypeLabels,
                    onChanged: (value) {
                      if (value == null) return;

                      setModalState(() {
                        selectedEventType = value;
                        selectedTemplate = _templatesForType(value).first;
                        titleController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  _dropDownBox(
                    hint: 'Событие',
                    value: selectedTemplate,
                    items: _templateItemsForType(selectedEventType),
                    onChanged: (value) {
                      if (value == null) return;

                      setModalState(() {
                        selectedTemplate = value;

                        if (value != _customOption) {
                          titleController.clear();
                        }
                      });
                    },
                  ),
                  if (selectedTemplate == _customOption) ...[
                    const SizedBox(height: 10),
                    _sheetTextField(
                      controller: titleController,
                      hint: 'Название события',
                    ),
                  ],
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
                        firstDate: _controller.firstAllowedDate,
                        lastDate: _controller.lastAllowedDate,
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
                            _formatDate(selectedDate),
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
                        final title = selectedTemplate == _customOption
                            ? titleController.text.trim()
                            : selectedTemplate;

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
                            type: selectedEventType,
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

    if (result == null) return;

    final success = await _controller.addCustomEvent(
      title: result.title,
      description: result.description,
      date: result.date,
      colorHex: result.colorHex,
      type: result.type,
    );

    if (!mounted) return;

    _showMessage(
      success
          ? 'Событие добавлено'
          : _controller.actionErrorMessage ?? 'Не удалось добавить событие',
    );
  }

  Future<void> _showEditMarkSheet(CalendarEvent event) async {
    if (!_canEditEvent(event)) {
      _showMessage('Это системное событие пока нельзя редактировать');
      return;
    }

    final titleController = TextEditingController(text: event.title);
    final descriptionController = TextEditingController(
      text: event.description,
    );

    DateTime selectedDate = event.date;
    String selectedColorHex = event.colorHex;

    String selectedEventType =
        _eventTypeLabels.containsKey(event.type) ? event.type : 'custom';

    final initialTemplates = _templatesForType(selectedEventType);

    String selectedTemplate =
        initialTemplates.contains(event.title) ? event.title : _customOption;

    if (selectedTemplate != _customOption) {
      titleController.clear();
    }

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
                  _dropDownBox(
                    hint: 'Тип события',
                    value: selectedEventType,
                    items: _eventTypeLabels,
                    onChanged: (value) {
                      if (value == null) return;

                      setModalState(() {
                        selectedEventType = value;
                        selectedTemplate = _templatesForType(value).first;
                        titleController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  _dropDownBox(
                    hint: 'Событие',
                    value: selectedTemplate,
                    items: _templateItemsForType(selectedEventType),
                    onChanged: (value) {
                      if (value == null) return;

                      setModalState(() {
                        selectedTemplate = value;

                        if (value != _customOption) {
                          titleController.clear();
                        }
                      });
                    },
                  ),
                  if (selectedTemplate == _customOption) ...[
                    const SizedBox(height: 10),
                    _sheetTextField(
                      controller: titleController,
                      hint: 'Название события',
                    ),
                  ],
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
                        firstDate: _controller.firstAllowedDate,
                        lastDate: _controller.lastAllowedDate,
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
                            _formatDate(selectedDate),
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
                              final title = selectedTemplate == _customOption
                                  ? titleController.text.trim()
                                  : selectedTemplate;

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
                                  type: selectedEventType,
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

    if (result == null) return;

    if (result.shouldDelete) {
      final success = await _controller.deleteCustomEvent(result.id);

      if (!mounted) return;

      _showMessage(
        success
            ? 'Событие удалено'
            : _controller.actionErrorMessage ?? 'Не удалось удалить событие',
      );

      return;
    }

    final success = await _controller.updateCustomEvent(
      id: result.id,
      title: result.title,
      description: result.description,
      date: result.date,
      colorHex: result.colorHex,
      type: result.type,
    );

    if (!mounted) return;

    _showMessage(
      success
          ? 'Событие обновлено'
          : _controller.actionErrorMessage ?? 'Не удалось обновить событие',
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

  Widget _dropDownBox({
    required String hint,
    required String? value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final safeValue = value != null && items.containsKey(value) ? value : null;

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
      items: items.entries
          .map(
            (entry) => DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            ),
          )
          .toList(),
      onChanged: onChanged,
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
  final String type;

  const _NewCalendarMark({
    required this.title,
    required this.description,
    required this.date,
    required this.colorHex,
    required this.type,
  });
}

class _EditedCalendarMark {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String colorHex;
  final String type;
  final bool shouldDelete;

  const _EditedCalendarMark._({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.colorHex,
    required this.type,
    required this.shouldDelete,
  });

  factory _EditedCalendarMark.save({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required String colorHex,
    required String type,
  }) {
    return _EditedCalendarMark._(
      id: id,
      title: title,
      description: description,
      date: date,
      colorHex: colorHex,
      type: type,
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
      type: 'custom',
      shouldDelete: true,
    );
  }
}