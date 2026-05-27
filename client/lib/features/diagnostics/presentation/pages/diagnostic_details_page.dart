import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/config/api_config.dart';

import '../../domain/entities/diagnostic_attachment.dart';
import '../../domain/entities/diagnostic_record.dart';
import '../helpers/diagnostic_file_opener.dart';
import '../state/diagnostics_controller.dart';
import '../widgets/diagnostic_attachment_tile.dart';
import '../widgets/diagnostic_status_chip.dart';
import 'diagnostic_form_page.dart';

class DiagnosticDetailsPage extends StatefulWidget {
  final DiagnosticRecord record;
  final DiagnosticsController controller;

  const DiagnosticDetailsPage({
    super.key,
    required this.record,
    required this.controller,
  });

  @override
  State<DiagnosticDetailsPage> createState() => _DiagnosticDetailsPageState();
}

class _DiagnosticDetailsPageState extends State<DiagnosticDetailsPage> {
  late DiagnosticRecord _record;

  DiagnosticsController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
  }

  Future<void> _openEditPage() async {
    final editedRecord = await Navigator.push<DiagnosticRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => DiagnosticFormPage(
          initialRecord: _record,
        ),
      ),
    );

    if (editedRecord == null) return;

    final updatedRecord = await _controller.updateRecord(editedRecord);

    if (!mounted) return;

    if (updatedRecord == null) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось обновить диагностику',
      );
      return;
    }

    setState(() {
      _record = updatedRecord;
    });

    _showMessage('Диагностика обновлена');
  }

  Future<void> _pickAttachmentFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      allowMultiple: false,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;

    if (file.bytes == null) {
      _showMessage('Не удалось прочитать файл');
      return;
    }

    const maxFileSize = 10 * 1024 * 1024;

    if (file.bytes!.length > maxFileSize) {
      _showMessage('Файл слишком большой. Максимум 10 МБ');
      return;
    }

    final attachment = await _controller.uploadAttachment(
      recordId: _record.id,
      fileName: file.name,
      bytes: file.bytes!,
    );

    if (!mounted) return;

    if (attachment == null) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось загрузить вложение',
      );
      return;
    }

    setState(() {
      _record = _record.copyWith(
        attachments: [
          attachment,
          ..._record.attachments,
        ],
      );
    });

    _showMessage('Вложение добавлено');
  }

  Future<void> _openAttachment(DiagnosticAttachment attachment) async {
    if (kIsWeb) {
      final url =
          '${ApiConfig.baseUrl}/diagnostics/${_record.id}/attachments/${attachment.id}/file';

      await openDiagnosticFileUrl(url: url);
      return;
    }

    final fileData = await _controller.downloadAttachment(
      recordId: _record.id,
      attachmentId: attachment.id,
    );

    if (!mounted) return;

    if (fileData == null) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось открыть вложение',
      );
      return;
    }

    try {
      await openDiagnosticFileBytes(
        bytes: fileData.bytes,
        fileName: fileData.fileName,
        contentType: fileData.contentType,
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
  Future<void> _deleteAttachment(String attachmentId) async {
    final success = await _controller.deleteAttachment(
      recordId: _record.id,
      attachmentId: attachmentId,
    );

    if (!mounted) return;

    if (!success) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось удалить вложение',
      );
      return;
    }

    setState(() {
      _record = _record.copyWith(
        attachments: _record.attachments.where((attachment) {
          return attachment.id != attachmentId;
        }).toList(),
      );
    });

    _showMessage('Вложение удалено');
  }

  Future<void> _deleteRecord() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1C20),
          title: const Text(
            'Удалить диагностику?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Запись и все её вложения будут удалены.',
            style: TextStyle(
              color: Colors.white70,
              height: 1.35,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Удалить',
                style: TextStyle(color: Color(0xFFFF5252)),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    final success = await _controller.deleteRecord(_record.id);

    if (!mounted) return;

    if (!success) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось удалить диагностику',
      );
      return;
    }

    Navigator.pop(context, null);
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day.$month.$year';
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _record);
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF101010),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMainInfo(),
                          const SizedBox(height: 16),
                          _infoBlock(
                            title: 'Описание',
                            text: _record.description,
                          ),
                          const SizedBox(height: 12),
                          _infoBlock(
                            title: 'Рекомендация',
                            text: _record.recommendation.trim().isEmpty
                                ? 'Рекомендация не указана'
                                : _record.recommendation,
                          ),
                          const SizedBox(height: 18),
                          _buildAttachmentsHeader(),
                          const SizedBox(height: 10),
                          _buildAttachmentsList(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1C2230),
            Color(0xFF13294E),
          ],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context, _record),
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
          ),
          const Expanded(
            child: Text(
              'Детали диагностики',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: _controller.isActionLoading ? null : _openEditPage,
            icon: const Icon(
              Icons.edit,
              color: Colors.white,
            ),
          ),
          IconButton(
            onPressed: _controller.isActionLoading ? null : _deleteRecord,
            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xFFFF5252),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainInfo() {
    final severityColor = _severityColor(_record.severity);
    final statusColor = _statusColor(_record.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: severityColor.withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _record.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              DiagnosticStatusChip(
                label: _severityLabel(_record.severity),
                color: severityColor,
              ),
              DiagnosticStatusChip(
                label: _statusLabel(_record.status),
                color: statusColor,
              ),
              if (_record.errorCode != null && _record.errorCode!.isNotEmpty)
                DiagnosticStatusChip(
                  label: _record.errorCode!,
                  color: const Color(0xFF8EA2FF),
                ),
              DiagnosticStatusChip(
                label: '${_record.mileage} км',
                color: Colors.white54,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Дата: ${_formatDate(_record.date)}',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBlock({
    required String title,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentsHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Вложения',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _controller.isActionLoading ? null : _pickAttachmentFile,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF2B6BFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.attach_file,
                  color: Colors.white,
                  size: 18,
                ),
                SizedBox(width: 4),
                Text(
                  'Добавить',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentsList() {
    if (_record.attachments.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'Файлы пока не прикреплены',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 14,
          ),
        ),
      );
    }

    return Column(
      children: _record.attachments.map((attachment) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: DiagnosticAttachmentTile(
            attachment: attachment,
            onOpenTap: () => _openAttachment(attachment),
            onDeleteTap: () => _deleteAttachment(attachment.id),
          ),
        );
      }).toList(),
    );
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'critical':
        return const Color(0xFFFF5252);
      case 'warning':
        return const Color(0xFFFFC107);
      case 'info':
        return const Color(0xFF2B6BFF);
      default:
        return Colors.white54;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return const Color(0xFFFF5252);
      case 'resolved':
        return const Color(0xFF20C997);
      default:
        return Colors.white54;
    }
  }

  String _severityLabel(String severity) {
    switch (severity) {
      case 'critical':
        return 'Критично';
      case 'warning':
        return 'Внимание';
      case 'info':
        return 'Инфо';
      default:
        return severity;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'Активно';
      case 'resolved':
        return 'Устранено';
      default:
        return status;
    }
  }
}