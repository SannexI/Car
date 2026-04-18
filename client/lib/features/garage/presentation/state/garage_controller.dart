import 'package:flutter/material.dart';

import '../../data/repositories/garage_repository_impl.dart';
import '../../domain/entities/garage_summary.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/usecases/get_garage_summary_usecase.dart';
import '../../domain/usecases/get_primary_vehicle_usecase.dart';

class GarageController extends ChangeNotifier {
  final GetPrimaryVehicleUseCase _getPrimaryVehicleUseCase;
  final GetGarageSummaryUseCase _getGarageSummaryUseCase;

  GarageController ({
    GetPrimaryVehicleUseCase? getPrimaryVehicleUseCase,
    GetGarageSummaryUseCase? getGarageSummaryUseCase,
  }) :_getPrimaryVehicleUseCase = getPrimaryVehicleUseCase ?? GetPrimaryVehicleUseCase(GarageRepositoryImpl()),
  _getGarageSummaryUseCase = getGarageSummaryUseCase ?? GetGarageSummaryUseCase(GarageRepositoryImpl());


  bool isLoading = false;
  String? errorMessage;
  Vehicle? vehicle;
  GarageSummary? summary;

  Future<void> loadGarage() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
      final loadVehicle = await _getPrimaryVehicleUseCase();
      final loadSummary = await _getGarageSummaryUseCase();
      vehicle = loadVehicle;
      summary = loadSummary;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}