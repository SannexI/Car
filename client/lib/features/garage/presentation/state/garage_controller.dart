import 'package:flutter/material.dart';

import '../../data/repositories/garage_repository_impl.dart';
import '../../data/vehicle_photo_assets.dart';
import '../../domain/entities/garage_summary.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/usecases/create_vehicle_usecase.dart';
import '../../domain/usecases/get_garage_summary_usecase.dart';
import '../../domain/usecases/get_primary_vehicle_usecase.dart';

class GarageController extends ChangeNotifier {
  final GetPrimaryVehicleUseCase _getPrimaryVehicleUseCase;
  final GetGarageSummaryUseCase _getGarageSummaryUseCase;
  final CreateVehicleUseCase _createVehicleUseCase;

  GarageController({
    GetPrimaryVehicleUseCase? getPrimaryVehicleUseCase,
    GetGarageSummaryUseCase? getGarageSummaryUseCase,
    CreateVehicleUseCase? createVehicleUseCase,
  })  : _getPrimaryVehicleUseCase =
            getPrimaryVehicleUseCase ??
            GetPrimaryVehicleUseCase(GarageRepositoryImpl()),
        _getGarageSummaryUseCase =
            getGarageSummaryUseCase ??
            GetGarageSummaryUseCase(GarageRepositoryImpl()),
        _createVehicleUseCase =
            createVehicleUseCase ?? CreateVehicleUseCase(GarageRepositoryImpl());

  bool isLoading = false;
  bool isSummaryLoading = false;

  String? errorMessage;

  GarageSummary? _summary;
  final List<Vehicle> _vehicles = [];

  int _selectedVehicleIndex = 0;

  DateTime _selectedExpenseMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  GarageSummary? get summary => _summary;

  Vehicle? get vehicle {
    if (_vehicles.isEmpty) {
      return null;
    }

    if (_selectedVehicleIndex < 0 || _selectedVehicleIndex >= _vehicles.length) {
      return _vehicles.first;
    }

    return _vehicles[_selectedVehicleIndex];
  }

  int get vehiclesCount => _vehicles.length;

  int get selectedVehicleIndex => _selectedVehicleIndex;

  double get currentExpenseAmount {
    return _summary?.monthlyExpenses ?? 0;
  }

  String get currentExpenseMonthLabel {
    return _summary?.monthlyExpensesLabel ??
        _expenseMonthLabel(_selectedExpenseMonth);
  }

  String get currentVehiclePhotoPath {
    return vehicleAssetPathByKey(vehicle?.photoKey);
  }

  bool get canGoToNextExpensePeriod {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    return _selectedExpenseMonth.isBefore(currentMonth);
  }

  Future<void> loadGarage() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final loadedVehicle = await _getPrimaryVehicleUseCase();

      _vehicles
        ..clear()
        ..add(loadedVehicle);

      _selectedVehicleIndex = 0;

      _summary = await _getGarageSummaryUseCase(
        vehicleId: loadedVehicle.id,
        month: _monthKey(_selectedExpenseMonth),
      );
    } catch (e) {
      final message = _formatException(e);

      if (message == 'В гараже пока нет автомобилей') {
        _vehicles.clear();
        _summary = null;
        _selectedVehicleIndex = 0;
        errorMessage = null;
      } else {
        errorMessage = message;
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addVehicle({
    required String brand,
    required String model,
    required int year,
    required String vin,
    required int currentOdometer,
    required String photoKey,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _createVehicleUseCase(
        brand: brand,
        model: model,
        year: year,
        vin: vin,
        currentOdometer: currentOdometer,
        photoKey: photoKey,
      );

      await loadGarage();

      return true;
    } catch (e) {
      errorMessage = _formatException(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void previousVehicle() {
    if (_vehicles.isEmpty) {
      return;
    }

    _selectedVehicleIndex--;

    if (_selectedVehicleIndex < 0) {
      _selectedVehicleIndex = _vehicles.length - 1;
    }

    _reloadSummaryForCurrentVehicle();
    notifyListeners();
  }

  void nextVehicle() {
    if (_vehicles.isEmpty) {
      return;
    }

    _selectedVehicleIndex = (_selectedVehicleIndex + 1) % _vehicles.length;

    _reloadSummaryForCurrentVehicle();
    notifyListeners();
  }

  void previousExpensePeriod() {
    final previousMonth = DateTime(
      _selectedExpenseMonth.year,
      _selectedExpenseMonth.month - 1,
    );

    _selectedExpenseMonth = previousMonth;

    _reloadSummaryForCurrentVehicle();
    notifyListeners();
  }

  void nextExpensePeriod() {
    if (!canGoToNextExpensePeriod) {
      return;
    }

    final nextMonth = DateTime(
      _selectedExpenseMonth.year,
      _selectedExpenseMonth.month + 1,
    );

    _selectedExpenseMonth = nextMonth;

    _reloadSummaryForCurrentVehicle();
    notifyListeners();
  }

  void updateCurrentVehiclePhoto(String photoKey) {
    final currentVehicle = vehicle;

    if (currentVehicle == null) {
      return;
    }

    _vehicles[_selectedVehicleIndex] = Vehicle(
      id: currentVehicle.id,
      brand: currentVehicle.brand,
      model: currentVehicle.model,
      year: currentVehicle.year,
      vin: currentVehicle.vin,
      currentOdometer: currentVehicle.currentOdometer,
      photoKey: photoKey,
      photoUrl: currentVehicle.photoUrl,
    );

    notifyListeners();
  }

  Future<void> refreshGarage() async {
    await loadGarage();
  }

  Future<void> _reloadSummaryForCurrentVehicle() async {
    final currentVehicle = vehicle;

    if (currentVehicle == null) {
      return;
    }

    try {
      isSummaryLoading = true;
      errorMessage = null;
      notifyListeners();

      _summary = await _getGarageSummaryUseCase(
        vehicleId: currentVehicle.id,
        month: _monthKey(_selectedExpenseMonth),
      );
    } catch (e) {
      errorMessage = _formatException(e);
    } finally {
      isSummaryLoading = false;
      notifyListeners();
    }
  }

  String _monthKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$year-$month';
  }

  String _expenseMonthLabel(DateTime date) {
    const months = [
      '',
      'Январь',
      'Февраль',
      'Март',
      'Апрель',
      'Май',
      'Июнь',
      'Июль',
      'Август',
      'Сентябрь',
      'Октябрь',
      'Ноябрь',
      'Декабрь',
    ];

    return '${months[date.month]} ${date.year}';
  }

  String _formatException(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}