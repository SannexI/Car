import 'diagnostic_attachment.dart';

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
  final List<DiagnosticAttachment> attachments;

  const DiagnosticRecord ({
    required this.id, 
    required this.title, 
    required this.description, 
    required this.recommendation, 
    required this.date, 
    required this.mileage, 
    required this.severity, 
    required this.status, 
    this.errorCode,
    this.attachments = const [],
  });

  DiagnosticRecord copyWith({ //Копируем сущности (энтити с записи)
    String? id,
    String? title,
    String? description,
    String? recommendation,
    DateTime? date,
    int? mileage,
    String? severity,
    String? status,
    String? errorCode,
    List<DiagnosticAttachment>? attachments,
  }) {
    return DiagnosticRecord( //Возвращаем их
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      recommendation: recommendation ?? this.recommendation,
      date: date ?? this.date,
      mileage: mileage ?? this.mileage,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      errorCode: errorCode ?? this.errorCode,
      attachments: attachments ?? this.attachments,
    );
  }
}