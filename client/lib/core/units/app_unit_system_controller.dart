import 'package:flutter/material.dart';

class AppUnitSystemController extends ChangeNotifier {
  AppUnitSystemController._();

  static final AppUnitSystemController instance = AppUnitSystemController._();

  String _unitSystemValue = 'metric';
  String get unitSystemValue => _unitSystemValue;
  bool get isMetric => _unitSystemValue == 'metric';
  bool get isImperial => _unitSystemValue == 'imperial';


  String _normalizeUnitSystem(String value) {
    switch (value.toLowerCase().trim()) {
      case 'imperial':
        return 'imperial';
      case 'metric':
      default: 
        return 'metric';
    }
  }

  void setUnitSystem(String value) {
    final normalized = _normalizeUnitSystem(value);

    if (_unitSystemValue == normalized) {
      return;
    }
    _unitSystemValue = normalized;
    notifyListeners();
  }
  void resetToDefault() {
    setUnitSystem('metric');
  }

}
