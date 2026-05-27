class AppUnitSystemMapper {
  const AppUnitSystemMapper._();

  static String fromApiUnitSystem(dynamic value) {
    final normalized = value?.toString().trim().toUpperCase();

    switch(normalized) {
      case 'IMPERIAL':
        return 'imperial';
      case 'METRIC':
      default:
        return 'metric';
    }
  }

  static String toApiUnitSystem(String value) {
    switch(value.toLowerCase().trim()) {
      case 'imperial':
        return  'IMPERIAL';
      case 'metric':
      default: 
        return 'METRIC';
    }
  }
}