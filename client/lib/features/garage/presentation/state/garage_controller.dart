import 'package:flutter/material.dart';

import '../../data/repositories/garage_repository_impl.dart';
import '../../domain/entities/garage_summary.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/usecases/get_garage_summary_usecase.dart';
import '../../domain/usecases/get_primary_vehicle_usecase.dart';

class GarageController extends ChangeNotifier {
  final GetPrimaryVehicleUseCase _getPrimaryVehicleUseCase;
  final GetGarageSummaryUseCase _getGarageSummaryUseCase;

  GarageController({
    GetPrimaryVehicleUseCase? getPrimaryVehicleUseCase,
    GetGarageSummaryUseCase? getGarageSummaryUseCase,
  })  : _getPrimaryVehicleUseCase =
            getPrimaryVehicleUseCase ?? GetPrimaryVehicleUseCase(GarageRepositoryImpl()),
        _getGarageSummaryUseCase =
            getGarageSummaryUseCase ?? GetGarageSummaryUseCase(GarageRepositoryImpl());

  bool isLoading = false;
  String? errorMessage;

  GarageSummary? _summary;
  final List<Vehicle> _vehicles = [];

  int _selectedVehicleIndex = 0;
  int _selectedExpenseIndex = 0;

  final List<GarageVehiclePhotoOption> availableVehiclePhotos = const [
    GarageVehiclePhotoOption(
      title: 'Ford Focus серебристый',
      assetPath: 'assets/images/ford.png',
    ),
    GarageVehiclePhotoOption(
      title: 'Ford Focus синий',
      assetPath: 'assets/images/toyota.png',
    ),
    GarageVehiclePhotoOption(
      title: 'Ford Focus тёмный',
      assetPath: 'assets/images/bmw.png',
    ),
  ];

  final List<GarageExpensePeriod> _expensePeriods = const [
    GarageExpensePeriod(
      label: 'Март 2026',
      amount: 13600,
    ),
    GarageExpensePeriod(
      label: 'Февраль 2026',
      amount: 9800,
    ),
    GarageExpensePeriod(
      label: 'Январь 2026',
      amount: 15400,
    ),
  ];

  GarageSummary? get summary => _summary;

  Vehicle? get vehicle {
    if (_vehicles.isEmpty) return null;
    return _vehicles[_selectedVehicleIndex];
  }

  int get vehiclesCount => _vehicles.length;
  int get selectedVehicleIndex => _selectedVehicleIndex;

  double get currentExpenseAmount => _expensePeriods[_selectedExpenseIndex].amount;
  String get currentExpenseMonthLabel => _expensePeriods[_selectedExpenseIndex].label;

  String get currentVehiclePhotoPath {
    final currentPhoto = vehicle?.photoUrl;
    if (currentPhoto == null || currentPhoto.isEmpty) {
      return availableVehiclePhotos.first.assetPath;
    }
    return currentPhoto;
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
        ..add(loadedVehicle)
        ..addAll(_buildDemoVehicles());

      _selectedVehicleIndex = 0;
      _selectedExpenseIndex = 0;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<Vehicle> _buildDemoVehicles() {
    return [
      Vehicle(
        id: 'vehicle_2',
        brand: 'Toyota',
        model: 'Camry',
        year: 2012,
        vin: 'JTNBE46K173045612',
        currentOdometer: 162300,
        photoUrl: 'assets/images/toyota.png',
      ),
      Vehicle(
        id: 'vehicle_3',
        brand: 'BMW',
        model: '320i',
        year: 2010,
        vin: 'WBAVA71070NL44218',
        currentOdometer: 184200,
        photoUrl: 'assets/images/bmw.png',
      ),
    ];
  }

  void previousVehicle() {
    if (_vehicles.isEmpty) return;

    _selectedVehicleIndex--;
    if (_selectedVehicleIndex < 0) {
      _selectedVehicleIndex = _vehicles.length - 1;
    }

    notifyListeners();
  }

  void nextVehicle() {
    if (_vehicles.isEmpty) return;

    _selectedVehicleIndex = (_selectedVehicleIndex + 1) % _vehicles.length;
    notifyListeners();
  }

  void previousExpensePeriod() {
    _selectedExpenseIndex--;
    if (_selectedExpenseIndex < 0) {
      _selectedExpenseIndex = _expensePeriods.length - 1;
    }
    notifyListeners();
  }

  void nextExpensePeriod() {
    _selectedExpenseIndex = (_selectedExpenseIndex + 1) % _expensePeriods.length;
    notifyListeners();
  }

  void updateCurrentVehiclePhoto(String assetPath) {
    final currentVehicle = vehicle;
    if (currentVehicle == null) return;

    _vehicles[_selectedVehicleIndex] = Vehicle(
      id: currentVehicle.id,
      brand: currentVehicle.brand,
      model: currentVehicle.model,
      year: currentVehicle.year,
      vin: currentVehicle.vin,
      currentOdometer: currentVehicle.currentOdometer,
      photoUrl: assetPath,
    );

    notifyListeners();
  }

  void addVehicle({
    required String brand,
    required String model,
    required int year,
    required String vin,
    required int currentOdometer,
    required String photoPath,
  }) {
    final newVehicle = Vehicle(
      id: 'vehicle_${DateTime.now().millisecondsSinceEpoch}',
      brand: brand,
      model: model,
      year: year,
      vin: vin,
      currentOdometer: currentOdometer,
      photoUrl: photoPath,
    );

    _vehicles.add(newVehicle);
    _selectedVehicleIndex = _vehicles.length - 1;

    notifyListeners();
  }
}

class GarageVehiclePhotoOption {
  final String title;
  final String assetPath;

  const GarageVehiclePhotoOption({
    required this.title,
    required this.assetPath,
  });
}

class GarageExpensePeriod {
  final String label;
  final double amount;

  const GarageExpensePeriod({
    required this.label,
    required this.amount,
  });
}