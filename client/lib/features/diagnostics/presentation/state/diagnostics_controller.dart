import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../data/repositories/diagnostics_repository_impl.dart';
import '../../domain/entities/diagnostic_attachment.dart';
import '../../domain/entities/diagnostic_file_data.dart';
import '../../domain/entities/diagnostic_record.dart';
import '../../domain/usecases/create_diagnostic_record_usecase.dart';
import '../../domain/usecases/delete_diagnostic_attachment_usecase.dart';
import '../../domain/usecases/delete_diagnostic_record_usecase.dart';
import '../../domain/usecases/download_diagnostic_attachment_usecase.dart';
import '../../domain/usecases/get_diagnostics_history_usecase.dart';
import '../../domain/usecases/update_diagnostic_record_usecase.dart';
import '../../domain/usecases/upload_diagnostic_attachment_usecase.dart';

enum DiagnosticsFilter {
  all,
  active,
  critical,
  resolved,
}

extension DiagnosticsFilterInfo on DiagnosticsFilter {
  String get title {
    switch (this) {
      case DiagnosticsFilter.all:
        return 'Все';
      case DiagnosticsFilter.active:
        return 'Активные';
      case DiagnosticsFilter.critical:
        return 'Критичные';
      case DiagnosticsFilter.resolved:
        return 'Устранённые';
    }
  }
}

class DiagnosticsController extends ChangeNotifier {
  final GetDiagnosticsHistoryUseCase _getDiagnosticsHistoryUseCase;
  final CreateDiagnosticRecordUseCase _createDiagnosticRecordUseCase;
  final UpdateDiagnosticRecordUseCase _updateDiagnosticRecordUseCase;
  final DeleteDiagnosticRecordUseCase _deleteDiagnosticRecordUseCase;
  final UploadDiagnosticAttachmentUseCase _uploadDiagnosticAttachmentUseCase;
  final DownloadDiagnosticAttachmentUseCase _downloadDiagnosticAttachmentUseCase;
  final DeleteDiagnosticAttachmentUseCase _deleteDiagnosticAttachmentUseCase;

  DiagnosticsController({
    GetDiagnosticsHistoryUseCase? getDiagnosticsHistoryUseCase,
    CreateDiagnosticRecordUseCase? createDiagnosticRecordUseCase,
    UpdateDiagnosticRecordUseCase? updateDiagnosticRecordUseCase,
    DeleteDiagnosticRecordUseCase? deleteDiagnosticRecordUseCase,
    UploadDiagnosticAttachmentUseCase? uploadDiagnosticAttachmentUseCase,
    DownloadDiagnosticAttachmentUseCase? downloadDiagnosticAttachmentUseCase,
    DeleteDiagnosticAttachmentUseCase? deleteDiagnosticAttachmentUseCase,
  })  : _getDiagnosticsHistoryUseCase = getDiagnosticsHistoryUseCase ??
            GetDiagnosticsHistoryUseCase(DiagnosticsRepositoryImpl()),
        _createDiagnosticRecordUseCase = createDiagnosticRecordUseCase ??
            CreateDiagnosticRecordUseCase(DiagnosticsRepositoryImpl()),
        _updateDiagnosticRecordUseCase = updateDiagnosticRecordUseCase ??
            UpdateDiagnosticRecordUseCase(DiagnosticsRepositoryImpl()),
        _deleteDiagnosticRecordUseCase = deleteDiagnosticRecordUseCase ??
            DeleteDiagnosticRecordUseCase(DiagnosticsRepositoryImpl()),
        _uploadDiagnosticAttachmentUseCase = uploadDiagnosticAttachmentUseCase ??
            UploadDiagnosticAttachmentUseCase(DiagnosticsRepositoryImpl()),
        _downloadDiagnosticAttachmentUseCase =
            downloadDiagnosticAttachmentUseCase ??
                DownloadDiagnosticAttachmentUseCase(
                  DiagnosticsRepositoryImpl(),
                ),
        _deleteDiagnosticAttachmentUseCase = deleteDiagnosticAttachmentUseCase ??
            DeleteDiagnosticAttachmentUseCase(DiagnosticsRepositoryImpl());

  bool isLoading = false;
  bool isActionLoading = false;

  String? errorMessage;
  String? actionErrorMessage;

  List<DiagnosticRecord> records = [];
  DiagnosticsFilter selectedFilter = DiagnosticsFilter.all;

  Future<void> loadDiagnostics() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final loadedRecords = await _getDiagnosticsHistoryUseCase();

      records = [...loadedRecords]..sort(_compareRecords);
    } catch (e) {
      errorMessage = _formatException(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectFilter(DiagnosticsFilter filter) {
    selectedFilter = filter;
    notifyListeners();
  }

  Future<DiagnosticRecord?> addRecord(DiagnosticRecord record) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final createdRecord = await _createDiagnosticRecordUseCase(record);

      records = [createdRecord, ...records]..sort(_compareRecords);

      return createdRecord;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return null;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<DiagnosticRecord?> updateRecord(DiagnosticRecord updatedRecord) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final savedRecord = await _updateDiagnosticRecordUseCase(updatedRecord);

      records = records.map((record) {
        if (record.id != savedRecord.id) {
          return record;
        }

        return savedRecord;
      }).toList()
        ..sort(_compareRecords);

      return savedRecord;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return null;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteRecord(String recordId) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      await _deleteDiagnosticRecordUseCase(recordId);

      records = records.where((record) => record.id != recordId).toList();

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<DiagnosticAttachment?> uploadAttachment({
    required String recordId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      final attachment = await _uploadDiagnosticAttachmentUseCase(
        recordId: recordId,
        fileName: fileName,
        bytes: bytes,
      );

      records = records.map((record) {
        if (record.id != recordId) {
          return record;
        }

        return record.copyWith(
          attachments: [
            attachment,
            ...record.attachments,
          ],
        );
      }).toList();

      return attachment;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return null;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<DiagnosticFileData?> downloadAttachment({
    required String recordId,
    required String attachmentId,
  }) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      return await _downloadDiagnosticAttachmentUseCase(
        recordId: recordId,
        attachmentId: attachmentId,
      );
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return null;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteAttachment({
    required String recordId,
    required String attachmentId,
  }) async {
    try {
      isActionLoading = true;
      actionErrorMessage = null;
      notifyListeners();

      await _deleteDiagnosticAttachmentUseCase(
        recordId: recordId,
        attachmentId: attachmentId,
      );

      records = records.map((record) {
        if (record.id != recordId) {
          return record;
        }

        return record.copyWith(
          attachments: record.attachments.where((attachment) {
            return attachment.id != attachmentId;
          }).toList(),
        );
      }).toList();

      return true;
    } catch (e) {
      actionErrorMessage = _formatException(e);
      return false;
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  List<DiagnosticRecord> get filteredRecords {
    return records.where((record) {
      switch (selectedFilter) {
        case DiagnosticsFilter.all:
          return true;

        case DiagnosticsFilter.active:
          return record.status == 'active';

        case DiagnosticsFilter.critical:
          return record.severity == 'critical';

        case DiagnosticsFilter.resolved:
          return record.status == 'resolved';
      }
    }).toList();
  }

  int get activeCount {
    return records.where((record) => record.status == 'active').length;
  }

  int get criticalCount {
    return records.where((record) => record.severity == 'critical').length;
  }

  int get resolvedCount {
    return records.where((record) => record.status == 'resolved').length;
  }

  int _compareRecords(DiagnosticRecord a, DiagnosticRecord b) {
    return b.date.compareTo(a.date);
  }

  String _formatException(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}