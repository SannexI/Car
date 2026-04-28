import '../../domain/repository/diagnostics_repository.dart';
import '../../domain/entities/diagnostic_record.dart';
import '../mocks/diagnostics_mock_data.dart';

class DiagnosticsRepositoryImpl extends DiagnosticsRepository {
  @override
  Future<List<DiagnosticRecord>> getDiagnosticsHistory() async {
    await Future.delayed(Duration(milliseconds: 400));
    return DiagnosticsMockData.records;
  } 
}