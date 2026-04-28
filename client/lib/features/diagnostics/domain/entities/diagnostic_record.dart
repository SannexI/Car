class DiagnosticRecord {
  final String id;
  final String title;
  final String description;
  final String recommendation;
  final DateTime date;
  final int mileage;
  final String severity; //Степень поломки: Критическая/ Не критическая (Возможно добавятся ещё степени)
  final String status;
  final String? errorCode;

  const DiagnosticRecord ({
    required this.id, 
    required this.title, 
    required this.description, 
    required this.recommendation, 
    required this.date, 
    required this.mileage, 
    required this.severity, 
    required this.status, 
    this.errorCode
  });
}