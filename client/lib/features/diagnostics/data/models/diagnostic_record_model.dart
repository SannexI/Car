import '../../domain/entities/diagnostic_record.dart';
import 'diagnostic_attachment_model.dart';

class DiagnosticRecordModel extends DiagnosticRecord {
  const DiagnosticRecordModel ({
    required super.id, 
    required super.title, 
    required super.description, 
    required super.recommendation, 
    required super.date, 
    required super.mileage, 
    required super.severity, 
    required super.status,
    super.errorCode,
    super.attachments = const [],
  });

  factory DiagnosticRecordModel.fromMap(Map<String, dynamic> map) {
    return DiagnosticRecordModel(
      id: map['id'] as String, 
      title: map['title'] as String, 
      description: map['description'] as String, 
      recommendation: map['recommendation'] as String, 
      date: DateTime.parse(map['date'] as String), 
      mileage: map['mileage'] as int, 
      severity: map['severity'] as String, 
      status: map['status'] as String,
      errorCode: map['errorCode'] as String?,
      attachments: (map['attachments'] as List<dynamic>? ?? [])
      .map(
        (item) => DiagnosticAttachmentModel.fromMap(
          item as Map<String, dynamic>
        ),
      )
      .toList()
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id':id,
      'title':title,
      'description':description,
      'recommendation':recommendation,
      'date':date,
      'mileage':mileage,
      'severity':severity,
      'status': status,
      'errorCode':errorCode,
      'attachments': attachments.map((attachments) {
        return DiagnosticAttachmentModel(
          id: attachments.id, 
          title: attachments.title, 
          fileName: attachments.fileName, 
          filePath: attachments.filePath, 
          type: attachments.type, 
          addedAt: attachments.addedAt
        ).toMap();
      }).toList(),
    };
  }
}