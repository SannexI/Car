import '../entities/diagnostic_record.dart';

abstract class DiagnosticsRepository {
  Future<List<DiagnosticRecord>> getDiagnosticsHistory();
}