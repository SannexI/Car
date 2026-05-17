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
  String? errorMessage;

  GarageSummary? _summary;
  final List<Vehicle> _vehicles = [];

  int _selectedVehicleIndex = 0;
  int _selectedExpenseIndex = 0;

  final List<GarageExpensePeriod> _expensePeriods = const [
    GarageExpensePeriod(
      label: 'Март 2026',
      amount: 0,
    ),
    GarageExpensePeriod(
      label: 'Февраль 2026',
      amount: 0,
    ),
    GarageExpensePeriod(
      label: 'Январь 2026',
      amount: 0,
    ),
  ];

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
    if (_expensePeriods.isEmpty) {
      return 0;
    }

    return _expensePeriods[_selectedExpenseIndex].amount;
  }

  String get currentExpenseMonthLabel {
    if (_expensePeriods.isEmpty) {
      return 'Нет данных';
    }

    return _expensePeriods[_selectedExpenseIndex].label;
  }

  String get currentVehiclePhotoPath {
    return vehicleAssetPathByKey(vehicle?.photoKey);
  }

  Future<void> loadGarage() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final loadedVehicle = await _getPrimaryVehicleUseCase();
      final loadedSummary = await _getGarageSummaryUseCase();

      _summary = loadedSummary;

      _vehicles
        ..clear()
        ..add(loadedVehicle);

      _selectedVehicleIndex = 0;
      _selectedExpenseIndex = 0;
    } catch (e) {
      final message = _formatException(e);

      if (message == 'В гараже пока нет автомобилей') {
        _vehicles.clear();
        _summary = null;
        _selectedVehicleIndex = 0;
        _selectedExpenseIndex = 0;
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

    notifyListeners();
  }

  void nextVehicle() {
    if (_vehicles.isEmpty) {
      return;
    }

    _selectedVehicleIndex = (_selectedVehicleIndex + 1) % _vehicles.length;
    notifyListeners();
  }

  void previousExpensePeriod() {
    if (_expensePeriods.isEmpty) {
      return;
    }

    _selectedExpenseIndex--;

    if (_selectedExpenseIndex < 0) {
      _selectedExpenseIndex = _expensePeriods.length - 1;
    }

    notifyListeners();
  }

  void nextExpensePeriod() {
    if (_expensePeriods.isEmpty) {
      return;
    }

    _selectedExpenseIndex = (_selectedExpenseIndex + 1) % _expensePeriods.length;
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

  String _formatException(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}

class GarageExpensePeriod {
  final String label;
  final double amount;

  const GarageExpensePeriod({
    required this.label,
    required this.amount,
  });
}