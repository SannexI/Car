import 'dart:typed_data';

import '../entities/diagnostic_attachment.dart';
import '../entities/diagnostic_file_data.dart';
import '../entities/diagnostic_record.dart';

abstract class DiagnosticsRepository {
  Future<List<DiagnosticRecord>> getDiagnosticsHistory({
    String? vehicleId,
    String? severity,
    String? status,
  });

  Future<DiagnosticRecord> getDiagnosticRecordById(String recordId);

  Future<DiagnosticRecord> createDiagnosticRecord(
    DiagnosticRecord record,
  );

  Future<DiagnosticRecord> updateDiagnosticRecord(
    DiagnosticRecord record,
  );

  Future<void> deleteDiagnosticRecord(String recordId);

  Future<DiagnosticAttachment> uploadDiagnosticAttachment({
    required String recordId,
    required String fileName,
    required Uint8List bytes,
  });

  Future<DiagnosticFileData> downloadDiagnosticAttachment({
    required String recordId,
    required String attachmentId,
  });

  Future<void> deleteDiagnosticAttachment({
    required String recordId,
    required String attachmentId,
  });
}