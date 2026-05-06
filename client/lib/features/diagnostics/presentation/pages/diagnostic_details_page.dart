import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/diagnostic_attachment.dart';
import '../../domain/entities/diagnostic_record.dart';
import '../widgets/diagnostic_attachment_tile.dart';
import '../widgets/diagnostic_status_chip.dart';
import 'diagnostic_form_page.dart';

class DiagnosticDetailsPage extends StatefulWidget {
  final DiagnosticRecord record;

  const DiagnosticDetailsPage({
    super.key,
    required this.record,
  });

  @override
  State<DiagnosticDetailsPage> createState() => _DiagnosticDetailsPageState();
}

class _DiagnosticDetailsPageState extends State<DiagnosticDetailsPage> {
  late DiagnosticRecord _record;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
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
                            text: _record.recommendation,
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
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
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
            onPressed: _openEditPage,
            icon: const Icon(
              Icons.edit,
              color: Colors.white,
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
            'Дата: ${_record.date.day}.${_record.date.month}.${_record.date.year}',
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
            'PDF-вложения',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _pickPdfFile,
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
          'PDF-файлы пока не прикреплены',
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
            onDeleteTap: () => _deleteAttachment(attachment.id),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _openEditPage() async {
    final updatedRecord = await Navigator.push<DiagnosticRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => DiagnosticFormPage(
          initialRecord: _record,
        ),
      ),
    );

    if (updatedRecord != null) {
      setState(() {
        _record = updatedRecord;
      });
    }
  }

  Future<void> _pickPdfFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    final file = result.files.single;

    if (file.path == null) {
      return;
    }

    final attachment = DiagnosticAttachment(
      id: 'attach_${DateTime.now().millisecondsSinceEpoch}',
      title: file.name.replaceAll('.pdf', ''),
      fileName: file.name,
      filePath: file.path!,
      type: 'pdf',
      addedAt: DateTime.now(),
    );

    setState(() {
      _record = _record.copyWith(
        attachments: [
          ..._record.attachments,
          attachment,
        ],
      );
    });
  }

  void _deleteAttachment(String attachmentId) {
    setState(() {
      _record = _record.copyWith(
        attachments: _record.attachments.where((attachment) {
          return attachment.id != attachmentId;
        }).toList(),
      );
    });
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