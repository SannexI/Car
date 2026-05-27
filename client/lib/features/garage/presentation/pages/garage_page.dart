import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/units/app_unit_formatter.dart';
import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../../shared/widgets/drawer/app_drawer.dart';
import '../../../ai/presentation/pages/ai_assistant_page.dart';
import '../../../calendar/presentation/pages/calendar_page.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import '../../data/vehicle_photo_assets.dart';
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
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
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
      return _buildErrorBody(scaffoldContext);
    }

    if (_controller.vehicle == null || _controller.summary == null) {
      return _buildEmptyGarageBody(scaffoldContext);
    }

    final vehicle = _controller.vehicle!;
    final summary = _controller.summary!;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: double.infinity,
        decoration: _pagePanelDecoration(context),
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

  Widget _buildEmptyGarageBody(BuildContext scaffoldContext) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: double.infinity,
        decoration: _pagePanelDecoration(context),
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 118),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: _cardColor(context),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: colors.onSurface.withOpacity(0.08),
                            ),
                          ),
                          child: Icon(
                            Icons.directions_car_rounded,
                            color: colors.primary,
                            size: 44,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'В гараже пока нет автомобилей',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colors.onSurface,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Добавьте первый автомобиль, чтобы отслеживать пробег, расходы, документы и плановое ТО.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurface.withOpacity(0.56),
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 26),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _showAddVehicleSheet,
                            icon: const Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Добавить автомобиль',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBody(BuildContext scaffoldContext) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: double.infinity,
        decoration: _pagePanelDecoration(context),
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 118),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: colors.error,
                          size: 52,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _controller.errorMessage ?? 'Ошибка загрузки гаража',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.error,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _controller.loadGarage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Повторить',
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
      MaterialPageRoute(
        builder: (_) => const AiAssistantPage(),
      ),
    );
  }

  Future<void> _showPhotoPickerForCurrentVehicle() async {
    final theme = Theme.of(context);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        final currentPhotoKey = _controller.vehicle?.photoKey;
        final colors = Theme.of(context).colorScheme;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Выберите фотографию автомобиля',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.onSurface,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: vehiclePhotoAssets.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final photo = vehiclePhotoAssets[index];
                    final isSelected = currentPhotoKey == photo.key;

                    return GestureDetector(
                      onTap: () {
                        _controller.updateCurrentVehiclePhoto(photo.key);
                        Navigator.pop(context);
                      },
                      child: _photoTile(
                        context: context,
                        assetPath: photo.assetPath,
                        title: photo.title,
                        isSelected: isSelected,
                        width: 170,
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

    String selectedPhotoKey = vehiclePhotoAssets.first.key;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
        ?AppColors.darkCard
        : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            final colors = theme.colorScheme;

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
                    Text(
                      'Добавить автомобиль',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onSurface,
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
                      hint: 'Пробег, ${AppUnitFormatter.distanceUnitLabel()}',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Фото автомобиля',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurface.withOpacity(0.68),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 135,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: vehiclePhotoAssets.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final photo = vehiclePhotoAssets[index];
                          final isSelected = selectedPhotoKey == photo.key;

                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                selectedPhotoKey = photo.key;
                              });
                            },
                            child: _photoTile(
                              context: context,
                              assetPath: photo.assetPath,
                              title: photo.title,
                              isSelected: isSelected,
                              width: 150,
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
                          backgroundColor: colors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          final brand = brandController.text.trim();
                          final model = modelController.text.trim();
                          final year = int.tryParse(
                            yearController.text.trim(),
                          );
                          final vin = vinController.text.trim();
                          final mileage = AppUnitFormatter.parseDistanceInputToKm(
                            mileageController.text.trim(),
                          );

                          if (brand.isEmpty ||
                              model.isEmpty ||
                              year == null ||
                              vin.isEmpty ||
                              mileage == null) {
                            _showMessage('Заполните все поля корректно');
                            return;
                          }

                          final isCreated = await _controller.addVehicle(
                            brand: brand,
                            model: model,
                            year: year,
                            vin: vin,
                            currentOdometer: mileage,
                            photoKey: selectedPhotoKey,
                          );

                          if (!mounted) {
                            return;
                          }

                          if (!isCreated) {
                            _showMessage(
                              _controller.errorMessage ??
                                  'Не удалось добавить автомобиль',
                            );
                            return;
                          }

                          Navigator.pop(sheetContext);
                          _showMessage('Автомобиль добавлен');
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        color: colors.onSurface,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: colors.onSurface.withOpacity(0.38),
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: isDark ? AppColors.darkField : AppColors.lightField,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _photoTile({
    required BuildContext context,
    required String assetPath,
    required String title,
    required bool isSelected,
    required double width,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? colors.primary
              : colors.onSurface.withOpacity(0.10),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isSelected
                  ? colors.primary
                  : colors.onSurface.withOpacity(0.70),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _pagePanelDecoration(BuildContext context) {
    final theme = Theme.of(context);

    return BoxDecoration(
      color: theme.brightness == Brightness.dark
        ? AppColors.darkPanel
        : AppColors.lightPanel,
      borderRadius: BorderRadius.circular(18),
    );
  }

  Color _cardColor(BuildContext context) {
    final theme = Theme.of(context);

    if (theme.brightness == Brightness.dark) {
      return AppColors.darkCard;
    }

    return AppColors.lightCard;
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}