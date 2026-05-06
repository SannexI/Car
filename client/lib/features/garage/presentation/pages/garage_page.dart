import 'package:flutter/material.dart';
import '../../../ai/presentation/pages/ai_assistant_page.dart';
import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../../shared/widgets/drawer/app_drawer.dart';
import '../../../calendar/presentation/pages/calendar_page.dart';
//import '../../../diagnostics/presentation/pages/diagnostics_page.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../state/garage_controller.dart';
import '../widgets/garage_header.dart';
import '../widgets/garage_summary_card.dart';
import '../widgets/odometer_block.dart';
import '../widgets/vehicle_card.dart';

class GaragePage extends StatefulWidget {
  const GaragePage({super.key});

  @override
  State<GaragePage> createState() => _GaragePageState();
}

class _GaragePageState extends State<GaragePage> {
  final GarageController _controller = GarageController();

  @override
  void initState() {
    super.initState();
    _controller.loadGarage();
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
          body: SafeArea(
            child: Builder(
              builder: (scaffoldContext) {
                return Stack(
                  children: [
                    _buildBody(scaffoldContext),

                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 8,
                      child: AppBottomBar(
                        currentIndex: 0,
                        onGarageTap: () {},
                        onAiTap: _openAi,
                        onExpensesTap: _openExpenses,
                      ),
                    ),
                  ],
                );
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

    if (_controller.vehicle == null || _controller.summary == null) {
      return const Center(
        child: Text(
          'Нет данных для отображения',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    final vehicle = _controller.vehicle!;
    final summary = _controller.summary!;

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
            GarageHeader(
              title: 'Гараж',
              onMenuTap: () {
                Scaffold.of(scaffoldContext).openDrawer();
              },
              onNotificationTap: _openNotifications,
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 118),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VehicleCard(
                      vehicle: vehicle,
                      backgroundImagePath: 'assets/images/skycity.png',
                      vehicleImagePath: _controller.currentVehiclePhotoPath,
                      vehiclesCount: _controller.vehiclesCount,
                      currentVehicleIndex: _controller.selectedVehicleIndex,
                      onPreviousTap: _controller.previousVehicle,
                      onNextTap: _controller.nextVehicle,
                      onImageTap: _showPhotoPickerForCurrentVehicle,
                    ),

                    const SizedBox(height: 16),

                    OdometerBlock(
                      currentOdometer: vehicle.currentOdometer,
                      onAddTap: _showAddVehicleSheet,
                    ),

                    const SizedBox(height: 14),

                    GarageSummaryCard.maintenance(
                      title: summary.plannedServiceTitle,
                      subtitle: summary.plannedServiceSubtitle,
                      onEditTap: _openCalendar,
                      onOpenTap: _openCalendar,
                    ),

                    const SizedBox(height: 12),

                    GarageSummaryCard.expenses(
                      amount: _controller.currentExpenseAmount,
                      monthLabel: _controller.currentExpenseMonthLabel,
                      onPreviousTap: _controller.previousExpensePeriod,
                      onNextTap: _controller.nextExpensePeriod,
                      onChartTap: _openExpenses,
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

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsPage(),
      ),
    );
  }

  /*void _openDiagnostics() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const DiagnosticsPage(),
      ),
    );
  }
  */

  void _openCalendar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CalendarPage(),
      ),
    );
  }

  void _openExpenses() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ExpensesPage(),
      ),
    );
  }

  void _openAi() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AiAssistantPage()),
    );
  }

  Future<void> _showPhotoPickerForCurrentVehicle() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF171717),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        final currentPath = _controller.currentVehiclePhotoPath;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Выберите фотографию автомобиля',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _controller.availableVehiclePhotos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final photo = _controller.availableVehiclePhotos[index];
                    final isSelected = currentPath == photo.assetPath;

                    return GestureDetector(
                      onTap: () {
                        _controller.updateCurrentVehiclePhoto(photo.assetPath);
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 170,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF101010),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2B6BFF)
                                : Colors.white.withOpacity(0.10),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: Image.asset(
                                photo.assetPath,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              photo.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF8EA2FF)
                                    : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddVehicleSheet() async {
    final brandController = TextEditingController();
    final modelController = TextEditingController();
    final yearController = TextEditingController();
    final vinController = TextEditingController();
    final mileageController = TextEditingController();

    String selectedPhotoPath = _controller.availableVehiclePhotos.first.assetPath;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171717),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                18,
                16,
                MediaQuery.of(context).viewInsets.bottom + 18,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Добавить автомобиль',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 16),

                    _sheetTextField(
                      controller: brandController,
                      hint: 'Марка',
                    ),

                    const SizedBox(height: 10),

                    _sheetTextField(
                      controller: modelController,
                      hint: 'Модель',
                    ),

                    const SizedBox(height: 10),

                    _sheetTextField(
                      controller: yearController,
                      hint: 'Год',
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 10),

                    _sheetTextField(
                      controller: vinController,
                      hint: 'VIN',
                    ),

                    const SizedBox(height: 10),

                    _sheetTextField(
                      controller: mileageController,
                      hint: 'Пробег',
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Фото автомобиля',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      height: 135,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _controller.availableVehiclePhotos.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final photo =
                              _controller.availableVehiclePhotos[index];
                          final isSelected =
                              selectedPhotoPath == photo.assetPath;

                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                selectedPhotoPath = photo.assetPath;
                              });
                            },
                            child: Container(
                              width: 150,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF101010),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF2B6BFF)
                                      : Colors.white.withOpacity(0.10),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Image.asset(
                                      photo.assetPath,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    photo.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isSelected
                                          ? const Color(0xFF8EA2FF)
                                          : Colors.white70,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 18),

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
                          final brand = brandController.text.trim();
                          final model = modelController.text.trim();
                          final year = int.tryParse(
                            yearController.text.trim(),
                          );
                          final vin = vinController.text.trim();
                          final mileage = int.tryParse(
                            mileageController.text.trim(),
                          );

                          if (brand.isEmpty ||
                              model.isEmpty ||
                              year == null ||
                              vin.isEmpty ||
                              mileage == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Заполните все поля корректно'),
                              ),
                            );
                            return;
                          }

                          _controller.addVehicle(
                            brand: brand,
                            model: model,
                            year: year,
                            vin: vin,
                            currentOdometer: mileage,
                            photoPath: selectedPhotoPath,
                          );

                          Navigator.pop(sheetContext);

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text('Автомобиль добавлен'),
                            ),
                          );
                        },
                        child: const Text(
                          'Добавить автомобиль',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    brandController.dispose();
    modelController.dispose();
    yearController.dispose();
    vinController.dispose();
    mileageController.dispose();
  }

  Widget _sheetTextField({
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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}