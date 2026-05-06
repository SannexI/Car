import '../../domain/entities/diagnostic_attachment.dart';

class DiagnosticAttachmentModel extends DiagnosticAttachment {
  const DiagnosticAttachmentModel({
    required super.id,
    required super.title,
    required super.fileName,
    required super.filePath,
    required super.type,
    required super.addedAt,
  });

  factory DiagnosticAttachmentModel.fromMap(Map<String, dynamic> map) {
    return DiagnosticAttachmentModel(
      id: map['id'] as String, 
      title: map['title'] as String, 
      fileName: map['fileName'] as String, 
      filePath: map['filePath'] as String, 
      type: map['type'] as String, 
      addedAt: DateTime.parse(map['addedAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id':id,
      'title':title,
      'fileName':fileName,
      'filePath': filePath,
      'type': type,
      'addedAt':addedAt,
    };
  }
}