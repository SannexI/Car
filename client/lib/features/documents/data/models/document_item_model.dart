import '../../domain/entities/document_item.dart';

class DocumentItemModel extends DocumentItem {
  const DocumentItemModel({
    required super.id,
    required super.type,
    required super.title,
    required super.description,
    super.fileUrl,
    super.expiresAt,
  });

  factory DocumentItemModel.fromMap(Map<String, dynamic>map) {
    return DocumentItemModel(
      id: map['id'] as String, 
      type: map['type'] as String, 
      title: map['title'] as String, 
      description: map['description'] as String, 
      expiresAt: map['expiresAt'] != null ? DateTime.parse(map['expiresAt'] as String)
      :null,
      fileUrl: map['fileUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id':id, 
      'type':type,
      'title': title,
      'description': description,
      'expiresAt': expiresAt?.toIso8601String(),
      'fileUrl': fileUrl,
    };
  }
}