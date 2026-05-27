import 'app_unit_system_controller.dart';

class AppUnitFormatter {
  const AppUnitFormatter._();

  static const double _kmToMiles = 0.621371;
  static const double _milesToKm = 1 / _kmToMiles;

  static const double _litersToGallons = 0.264172;
  static const double _gallonsToLiters = 1 / _litersToGallons;

  static String distanceUnitLabel() {
    final units = AppUnitSystemController.instance;

    if (units.isImperial) {
      return 'mi';
    }

    return 'км';
  }

  static String volumeUnitLabel() {
    final units = AppUnitSystemController.instance;

    if (units.isImperial) {
      return 'gal';
    }

    return 'л';
  }

  static double distanceKmToDisplay(num kilometers) {
    final units = AppUnitSystemController.instance;

    if (units.isImperial) {
      return kilometers * _kmToMiles;
    }

    return kilometers.toDouble();
  }

  static double volumeLitersToDisplay(num liters) {
    final units = AppUnitSystemController.instance;

    if (units.isImperial) {
      return liters * _litersToGallons;
    }

    return liters.toDouble();
  }

  static int? parseDistanceInputToKm(String value) {
    final normalized = value
        .trim()
        .replaceAll(' ', '')
        .replaceAll(',', '.');

    if (normalized.isEmpty) {
      return null;
    }

    final parsed = double.tryParse(normalized);

    if (parsed == null || parsed < 0) {
      return null;
    }

    final units = AppUnitSystemController.instance;

    if (units.isImperial) {
      return (parsed * _milesToKm).round();
    }

    return parsed.round();
  }

  static double? parseVolumeInputToLiters(String value) {
    final normalized = value
        .trim()
        .replaceAll(' ', '')
        .replaceAll(',', '.');

    if (normalized.isEmpty) {
      return null;
    }

    final parsed = double.tryParse(normalized);

    if (parsed == null || parsed < 0) {
      return null;
    }

    final units = AppUnitSystemController.instance;

    if (units.isImperial) {
      return parsed * _gallonsToLiters;
    }

    return parsed;
  }

  static String distanceKm(
    num kilometers, {
    int fractionDigits = 0,
  }) {
    final displayValue = distanceKmToDisplay(kilometers);

    return '${_formatNumber(displayValue, fractionDigits)} ${distanceUnitLabel()}';
  }

  static String odometerKm(
    num kilometers, {
    int fractionDigits = 0,
  }) {
    return distanceKm(
      kilometers,
      fractionDigits: fractionDigits,
    );
  }

  static String odometerValueKm(
    num kilometers, {
    int fractionDigits = 0,
  }) {
    final displayValue = distanceKmToDisplay(kilometers);

    return _formatNumber(displayValue, fractionDigits);
  }

  static String volumeLiters(
    num liters, {
    int fractionDigits = 1,
  }) {
    final displayValue = volumeLitersToDisplay(liters);

    return '${_formatNumber(displayValue, fractionDigits)} ${volumeUnitLabel()}';
  }

  static String volumeValueLiters(
    num liters, {
    int fractionDigits = 1,
  }) {
    final displayValue = volumeLitersToDisplay(liters);

    return _formatNumber(displayValue, fractionDigits);
  }

  static String fuelConsumptionLitersPer100Km(
    num litersPer100Km, {
    int fractionDigits = 1,
  }) {
    final units = AppUnitSystemController.instance;

    if (units.isImperial) {
      if (litersPer100Km <= 0) {
        return '— mpg';
      }

      final mpg = 235.214583 / litersPer100Km;

      return '${_formatNumber(mpg, fractionDigits)} mpg';
    }

    return '${_formatNumber(litersPer100Km, fractionDigits)} л/100 км';
  }


  static String amountRub(
    num value, {
    int fractionDigits = 0,
  }) {
    return '${_formatNumber(value, fractionDigits)} ₽';
  }

  static String number(
    num value, {
    int fractionDigits = 0,
  }) {
    return _formatNumber(value, fractionDigits);
  }

  static String _formatNumber(
    num value,
    int fractionDigits,
  ) {
    final raw = value.toStringAsFixed(fractionDigits);

    final parts = raw.split('.');
    final integerPart = parts.first;
    final decimalPart = parts.length > 1 ? parts[1] : '';

    final formattedInteger = _formatIntegerWithSpaces(integerPart);

    if (fractionDigits == 0 || decimalPart.replaceAll('0', '').isEmpty) {
      return formattedInteger;
    }

    return '$formattedInteger,${decimalPart.replaceAll(RegExp(r'0+$'), '')}';
  }

  static String _formatIntegerWithSpaces(String value) {
    final isNegative = value.startsWith('-');
    final raw = isNegative ? value.substring(1) : value;

    final buffer = StringBuffer();

    for (int i = 0; i < raw.length; i++) {
      final reversedIndex = raw.length - i;

      buffer.write(raw[i]);

      if (reversedIndex > 1 && reversedIndex % 3 == 1) {
        buffer.write(' ');
      }
    }

    if (isNegative) {
      return '-$buffer';
    }

    return buffer.toString();
  }
}