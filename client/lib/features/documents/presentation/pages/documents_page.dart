import 'dart:async';
import 'dart:typed_data';

import 'package:client/shared/widgets/drawer/app_drawer.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../calendar/data/repositories/calendar_repository_impl.dart';
import '../../../calendar/domain/entities/calendar_event.dart';
import '../../../calendar/domain/usecases/create_calendar_event_usecase.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../garage/presentation/pages/garage_page.dart';
import '../../domain/entities/document_item.dart';
import '../helpers/document_file_opener.dart';
import '../state/documents_controller.dart';
import '../widgets/document_card.dart';
import '../../../../shared/events/app_refresh_bus.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  final DocumentsController _controller = DocumentsController();

  StreamSubscription<void>? _documentsChangedSubscription;
  int _handledDocumentsRevision = 0;

  final CreateCalendarEventUseCase _createCalendarEventUseCase =
      CreateCalendarEventUseCase(CalendarRepositoryImpl());

  static const Map<String, String> _documentTypeLabels = {
    'REGISTRATION_CERTIFICATE': 'СТС',
    'VEHICLE_PASSPORT': 'ПТС',
    'OSAGO': 'ОСАГО',
    'CASCO': 'КАСКО',
    'DRIVER_LICENSE': 'Права',
    'POWER_OF_ATTORNEY': 'Доверенность',
    'PURCHASE_CONTRACT': 'ДКП',
    'LEASE_AGREEMENT': 'Лизинг / аренда',
    'OTHER': 'Другое',
  };

  @override
  void initState() {
    super.initState();

    _handledDocumentsRevision = AppRefreshBus.documentsRevision;

    _controller.loadDocuments();

    _documentsChangedSubscription =
        AppRefreshBus.documentsChangedStream.listen((_) {
      _handleDocumentsChanged();
    });
  }

  @override
  void dispose() {
    _documentsChangedSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _handleDocumentsChanged() {
    if (!mounted) {
      return;
    }

    if (_handledDocumentsRevision == AppRefreshBus.documentsRevision) {
      return;
    }

    _handledDocumentsRevision = AppRefreshBus.documentsRevision;

    _controller.loadDocuments();
  }

  Future<void> _openDocumentFile(DocumentItem document) async {
    final fileUrl = document.fileUrl?.trim();

    if (fileUrl == null || fileUrl.isEmpty) {
      _showMessage('Файл не прикреплён');
      return;
    }

    final fileData = await _controller.downloadDocumentFile(document.id);

    if (!mounted) return;

    if (fileData == null) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось открыть файл',
      );
      return;
    }

    try {
      await openDocumentFileBytes(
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

  Future<void> _showAddDocumentSheet() async {
    final result = await _showDocumentSheet(
      title: 'Добавить документ',
      initialId: null,
      initialType: 'OSAGO',
      initialSeries: null,
      initialNumber: null,
      initialIssuedBy: null,
      initialIssuedAt: null,
      initialDescription: '',
      initialExpiresAt: null,
      initialFileUrl: null,
      canDelete: false,
    );

    if (result == null || result.shouldDelete) {
      return;
    }

    final createdDocument = await _controller.addDocument(
      type: result.type,
      title: result.title,
      series: result.series,
      number: result.number,
      issuedBy: result.issuedBy,
      issuedAt: result.issuedAt,
      description: result.description,
      expiresAt: result.expiresAt,
      fileUrl: null,
    );

    if (!mounted) return;

    if (createdDocument == null) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось добавить документ',
      );
      return;
    }

    DocumentItem finalDocument = createdDocument;

    if (result.fileName != null && result.fileBytes != null) {
      final uploadedDocument = await _controller.uploadDocumentFile(
        documentId: createdDocument.id,
        fileName: result.fileName!,
        bytes: result.fileBytes!,
      );

      if (!mounted) return;

      if (uploadedDocument == null) {
        _showMessage(
          _controller.actionErrorMessage ??
              'Документ добавлен, но файл не загружен',
        );
        return;
      }

      finalDocument = uploadedDocument;
    }

    _showMessage('Документ добавлен');

    await _maybeOfferDocumentReminder(finalDocument);
  }

  Future<void> _showEditDocumentSheet(DocumentItem document) async {
    final result = await _showDocumentSheet(
      title: 'Редактировать документ',
      initialId: document.id,
      initialType: _normalizeDocumentType(document.type),
      initialSeries: document.series,
      initialNumber: document.number,
      initialIssuedBy: document.issuedBy,
      initialIssuedAt: document.issuedAt,
      initialDescription: document.description,
      initialExpiresAt: document.expiresAt,
      initialFileUrl: document.fileUrl,
      canDelete: true,
    );

    if (result == null) {
      return;
    }

    if (result.shouldDelete) {
      final success = await _controller.deleteDocument(document.id);

      if (!mounted) return;

      _showMessage(
        success
            ? 'Документ удалён'
            : _controller.actionErrorMessage ?? 'Не удалось удалить документ',
      );

      return;
    }

    final updatedDocument = await _controller.updateDocument(
      id: document.id,
      vehicleId: document.vehicleId,
      type: result.type,
      title: result.title,
      series: result.series,
      number: result.number,
      issuedBy: result.issuedBy,
      issuedAt: result.issuedAt,
      description: result.description,
      expiresAt: result.expiresAt,
      fileUrl: document.fileUrl,
    );

    if (!mounted) return;

    if (updatedDocument == null) {
      _showMessage(
        _controller.actionErrorMessage ?? 'Не удалось обновить документ',
      );
      return;
    }

    if (result.fileName != null && result.fileBytes != null) {
      final uploadedDocument = await _controller.uploadDocumentFile(
        documentId: updatedDocument.id,
        fileName: result.fileName!,
        bytes: result.fileBytes!,
      );

      if (!mounted) return;

      if (uploadedDocument == null) {
        _showMessage(
          _controller.actionErrorMessage ??
              'Документ обновлён, но файл не загружен',
        );
        return;
      }
    }

    _showMessage('Документ обновлён');
  }

  Future<_DocumentSheetResult?> _showDocumentSheet({
    required String title,
    required String? initialId,
    required String initialType,
    required String? initialSeries,
    required String? initialNumber,
    required String? initialIssuedBy,
    required DateTime? initialIssuedAt,
    required String initialDescription,
    required DateTime? initialExpiresAt,
    required String? initialFileUrl,
    required bool canDelete,
  }) async {
    final seriesController = TextEditingController(text: initialSeries ?? '');
    final numberController = TextEditingController(text: initialNumber ?? '');
    final issuedByController =
        TextEditingController(text: initialIssuedBy ?? '');
    final descriptionController =
        TextEditingController(text: initialDescription);

    final initialFileUrlText = initialFileUrl ?? '';

    String selectedType = _normalizeDocumentType(initialType);
    DateTime? selectedIssuedAt = initialIssuedAt;
    DateTime? selectedExpiresAt = initialExpiresAt;

    String? selectedFileName;
    Uint8List? selectedFileBytes;

    Future<void> pickFile(StateSetter setModalState) async {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
        withData: true,
      );

      if (picked == null || picked.files.isEmpty) {
        return;
      }

      final file = picked.files.single;

      if (file.bytes == null) {
        _showMessage('Не удалось прочитать файл');
        return;
      }

      const maxFileSize = 10 * 1024 * 1024;

      if (file.bytes!.length > maxFileSize) {
        _showMessage('Файл слишком большой. Максимум 10 МБ');
        return;
      }

      setModalState(() {
        selectedFileName = file.name;
        selectedFileBytes = file.bytes;
      });
    }

    final result = await showModalBottomSheet<_DocumentSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF171717),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final labels = _labelsForDocumentType(selectedType);

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                18,
                18,
                18,
                MediaQuery.of(context).viewInsets.bottom + 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Тип документа',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _documentTypeLabels.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final entry =
                            _documentTypeLabels.entries.elementAt(index);

                        return _documentTypeChip(
                          title: entry.value,
                          value: entry.key,
                          selectedType: selectedType,
                          onTap: () {
                            setModalState(() {
                              selectedType = entry.key;
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (labels.showSeries) ...[
                    _sheetTextField(
                      controller: seriesController,
                      hint: labels.seriesLabel,
                    ),
                    const SizedBox(height: 10),
                  ],
                  _sheetTextField(
                    controller: numberController,
                    hint: labels.numberLabel,
                  ),
                  const SizedBox(height: 10),
                  _sheetTextField(
                    controller: issuedByController,
                    hint: labels.issuedByLabel,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 14),
                  _dateBox(
                    title: selectedIssuedAt == null
                        ? labels.issuedAtLabel
                        : '${labels.issuedAtLabel}: ${_formatDate(selectedIssuedAt!)}',
                    isSelected: selectedIssuedAt != null,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedIssuedAt ?? DateTime.now(),
                        firstDate: DateTime(1990, 1, 1),
                        lastDate: DateTime(2035, 12, 31),
                      );

                      if (picked != null) {
                        setModalState(() {
                          selectedIssuedAt = picked;
                        });
                      }
                    },
                    onClear: selectedIssuedAt == null
                        ? null
                        : () {
                            setModalState(() {
                              selectedIssuedAt = null;
                            });
                          },
                  ),
                  const SizedBox(height: 10),
                  _dateBox(
                    title: selectedExpiresAt == null
                        ? labels.expiresAtLabel
                        : '${labels.expiresAtLabel}: ${_formatDate(selectedExpiresAt!)}',
                    isSelected: selectedExpiresAt != null,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedExpiresAt ?? DateTime.now(),
                        firstDate: DateTime(2020, 1, 1),
                        lastDate: DateTime(2035, 12, 31),
                      );

                      if (picked != null) {
                        setModalState(() {
                          selectedExpiresAt = picked;
                        });
                      }
                    },
                    onClear: selectedExpiresAt == null
                        ? null
                        : () {
                            setModalState(() {
                              selectedExpiresAt = null;
                            });
                          },
                  ),
                  const SizedBox(height: 10),
                  _sheetTextField(
                    controller: descriptionController,
                    hint: 'Заметка',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => pickFile(setModalState),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF101010),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.attach_file,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              selectedFileName ??
                                  (initialFileUrlText.trim().isNotEmpty
                                      ? 'Файл уже прикреплён'
                                      : 'Выбрать файл'),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: selectedFileName == null
                                    ? Colors.white54
                                    : Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (selectedFileName != null)
                            GestureDetector(
                              onTap: () {
                                setModalState(() {
                                  selectedFileName = null;
                                  selectedFileBytes = null;
                                });
                              },
                              child: const Icon(
                                Icons.close,
                                color: Colors.white54,
                                size: 18,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (initialId != null &&
                      initialFileUrlText.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.16),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          final document = DocumentItem(
                            id: initialId,
                            type: selectedType,
                            title: _buildDocumentTitle(
                              type: selectedType,
                              series: seriesController.text,
                              number: numberController.text,
                            ),
                            series: _nullableTrim(seriesController.text),
                            number: _nullableTrim(numberController.text),
                            issuedBy: _nullableTrim(issuedByController.text),
                            issuedAt: selectedIssuedAt,
                            description: descriptionController.text.trim(),
                            expiresAt: selectedExpiresAt,
                            fileUrl: initialFileUrlText,
                          );

                          await _openDocumentFile(document);
                        },
                        icon: const Icon(
                          Icons.open_in_new,
                          color: Colors.white70,
                          size: 18,
                        ),
                        label: const Text(
                          'Открыть файл',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (canDelete)
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFFFF5252),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(
                                  sheetContext,
                                  const _DocumentSheetResult.delete(),
                                );
                              },
                              child: const Text(
                                'Удалить',
                                style: TextStyle(
                                  color: Color(0xFFFF5252),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _saveDocumentButton(
                            sheetContext: sheetContext,
                            selectedType: selectedType,
                            seriesController: seriesController,
                            numberController: numberController,
                            issuedByController: issuedByController,
                            descriptionController: descriptionController,
                            selectedIssuedAt: selectedIssuedAt,
                            selectedExpiresAt: selectedExpiresAt,
                            selectedFileName: selectedFileName,
                            selectedFileBytes: selectedFileBytes,
                          ),
                        ),
                      ],
                    )
                  else
                    _saveDocumentButton(
                      sheetContext: sheetContext,
                      selectedType: selectedType,
                      seriesController: seriesController,
                      numberController: numberController,
                      issuedByController: issuedByController,
                      descriptionController: descriptionController,
                      selectedIssuedAt: selectedIssuedAt,
                      selectedExpiresAt: selectedExpiresAt,
                      selectedFileName: selectedFileName,
                      selectedFileBytes: selectedFileBytes,
                    ),
                ],
              ),
            );
          },
        );
      },
    );

    seriesController.dispose();
    numberController.dispose();
    issuedByController.dispose();
    descriptionController.dispose();

    return result;
  }

  Widget _saveDocumentButton({
    required BuildContext sheetContext,
    required String selectedType,
    required TextEditingController seriesController,
    required TextEditingController numberController,
    required TextEditingController issuedByController,
    required TextEditingController descriptionController,
    required DateTime? selectedIssuedAt,
    required DateTime? selectedExpiresAt,
    required String? selectedFileName,
    required Uint8List? selectedFileBytes,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2B6BFF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () {
          final number = numberController.text.trim();

          if (number.length < 2) {
            _showMessage('Введите номер документа');
            return;
          }

          final title = _buildDocumentTitle(
            type: selectedType,
            series: seriesController.text,
            number: numberController.text,
          );

          Navigator.pop(
            sheetContext,
            _DocumentSheetResult.save(
              type: selectedType,
              title: title,
              series: _nullableTrim(seriesController.text),
              number: _nullableTrim(numberController.text),
              issuedBy: _nullableTrim(issuedByController.text),
              issuedAt: selectedIssuedAt,
              description: descriptionController.text.trim(),
              expiresAt: selectedExpiresAt,
              fileName: selectedFileName,
              fileBytes: selectedFileBytes,
            ),
          );
        },
        child: const Text(
          'Сохранить',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Future<void> _maybeOfferDocumentReminder(DocumentItem document) async {
    if (document.expiresAt == null) {
      return;
    }

    final shouldCreate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1C20),
          title: const Text(
            'Создать напоминание?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Добавить в календарь событие "${document.title}" '
            'на ${_formatDate(document.expiresAt!)}?',
            style: const TextStyle(
              color: Colors.white70,
              height: 1.35,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Не сейчас'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Создать'),
            ),
          ],
        );
      },
    );

    if (shouldCreate != true) {
      return;
    }

    await _createDocumentReminder(document);
  }

  Future<void> _createDocumentReminder(DocumentItem document) async {
    try {
      final descriptionParts = <String>[
        'Напоминание по документу "${document.title}".',
      ];

      if (document.description.trim().isNotEmpty) {
        descriptionParts.add('Описание: ${document.description}');
      }

      final event = CalendarEvent(
        id: '',
        title: document.title,
        description: descriptionParts.join('\n'),
        date: document.expiresAt!,
        type: 'custom_document',
        colorHex: '#FFC107',
      );

      await _createCalendarEventUseCase(event);

      if (!mounted) return;

      _showMessage('Напоминание добавлено в календарь');
    } catch (e) {
      if (!mounted) return;

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Widget _documentTypeChip({
    required String title,
    required String value,
    required String selectedType,
    required VoidCallback onTap,
  }) {
    final isSelected = selectedType == value;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2B6BFF) : const Color(0xFF101010),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2B6BFF)
                : Colors.white.withOpacity(0.08),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _sheetTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF101010),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _dateBox({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    required VoidCallback? onClear,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF101010),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month,
              color: Colors.white70,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white54,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Icon(
                  Icons.close,
                  color: Colors.white54,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  String? _nullableTrim(String value) {
    final trimmed = value.trim();

    if (trimmed.isEmpty) {
      return null;
    }

    return trimmed;
  }

  _DocumentFieldLabels _labelsForDocumentType(String type) {
    switch (type) {
      case 'OSAGO':
      case 'CASCO':
        return const _DocumentFieldLabels(
          showSeries: true,
          seriesLabel: 'Серия полиса',
          numberLabel: 'Номер полиса',
          issuedByLabel: 'Страховая компания',
          issuedAtLabel: 'Дата начала',
          expiresAtLabel: 'Дата окончания',
        );

      case 'DRIVER_LICENSE':
        return const _DocumentFieldLabels(
          showSeries: true,
          seriesLabel: 'Серия',
          numberLabel: 'Номер',
          issuedByLabel: 'Кем выдано',
          issuedAtLabel: 'Дата выдачи',
          expiresAtLabel: 'Срок действия',
        );

      case 'POWER_OF_ATTORNEY':
        return const _DocumentFieldLabels(
          showSeries: false,
          seriesLabel: 'Серия',
          numberLabel: 'Номер доверенности',
          issuedByLabel: 'Кем выдана / нотариус',
          issuedAtLabel: 'Дата оформления',
          expiresAtLabel: 'Срок действия',
        );

      case 'PURCHASE_CONTRACT':
        return const _DocumentFieldLabels(
          showSeries: false,
          seriesLabel: 'Серия',
          numberLabel: 'Номер договора',
          issuedByLabel: 'Продавец / организация',
          issuedAtLabel: 'Дата договора',
          expiresAtLabel: 'Срок действия',
        );

      case 'LEASE_AGREEMENT':
        return const _DocumentFieldLabels(
          showSeries: false,
          seriesLabel: 'Серия',
          numberLabel: 'Номер договора',
          issuedByLabel: 'Компания',
          issuedAtLabel: 'Дата договора',
          expiresAtLabel: 'Срок действия',
        );

      case 'REGISTRATION_CERTIFICATE':
      case 'VEHICLE_PASSPORT':
      default:
        return const _DocumentFieldLabels(
          showSeries: true,
          seriesLabel: 'Серия',
          numberLabel: 'Номер',
          issuedByLabel: 'Кем выдан',
          issuedAtLabel: 'Дата выдачи',
          expiresAtLabel: 'Срок действия',
        );
    }
  }

  String _buildDocumentTitle({
    required String type,
    required String? series,
    required String? number,
  }) {
    final label = _documentTypeLabels[type] ?? 'Документ';

    final parts = [
      if (series != null && series.trim().isNotEmpty) series.trim(),
      if (number != null && number.trim().isNotEmpty) number.trim(),
    ];

    if (parts.isEmpty) {
      return label;
    }

    return '$label № ${parts.join(' ')}';
  }

  String _normalizeDocumentType(String type) {
    final normalized = type.trim().toUpperCase();

    if (_documentTypeLabels.containsKey(normalized)) {
      return normalized;
    }

    switch (normalized) {
      case 'INSURANCE':
      case 'СТРАХОВКА':
      case 'ОСАГО':
        return 'OSAGO';
      case 'PTS':
      case 'ПТС':
        return 'VEHICLE_PASSPORT';
      case 'STS':
      case 'СТС':
        return 'REGISTRATION_CERTIFICATE';
      case 'LICENSE':
      case 'ПРАВА':
        return 'DRIVER_LICENSE';
      case 'LEASE':
      case 'ЛИЗИНГ':
        return 'LEASE_AGREEMENT';
      default:
        return 'OTHER';
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day.$month.$year';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0D0D0D),
          drawer: const AppDrawer(),
          bottomNavigationBar: AppBottomBar(
            currentIndex: 0,
            onGarageTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const GaragePage()),
              );
            },
            onAiTap: () {},
            onExpensesTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ExpensesPage()),
              );
            },
          ),
          body: SafeArea(
            child: Builder(
              builder: (scaffoldContext) {
                return _buildBody(scaffoldContext);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext scaffoldContext) {
    if (_controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_controller.errorMessage != null) {
      return Center(
        child: Text(
          _controller.errorMessage!,
          style: const TextStyle(color: Colors.redAccent),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF101010),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            _buildHeader(scaffoldContext),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                child: Column(
                  children: [
                    Expanded(
                      child: _controller.documents.isEmpty
                          ? const Center(
                              child: Text(
                                'Документов пока нет',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: _controller.documents.length,
                              itemBuilder: (context, index) {
                                final document = _controller.documents[index];

                                return DocumentCard(
                                  document: document,
                                  onTap: () => _showEditDocumentSheet(
                                    document,
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 8),
                    _buildAddDocumentButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext scaffoldContext) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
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
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Scaffold.of(scaffoldContext).openDrawer();
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.menu,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Мои документы',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddDocumentButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF1A1F6C),
              Color(0xFF2D3CFF),
              Color(0xFF1A1F6C),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D3CFF).withOpacity(0.18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _controller.isActionLoading ? null : _showAddDocumentSheet,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            _controller.isActionLoading ? 'Сохраняем...' : 'Добавить документ',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _DocumentFieldLabels {
  final bool showSeries;
  final String seriesLabel;
  final String numberLabel;
  final String issuedByLabel;
  final String issuedAtLabel;
  final String expiresAtLabel;

  const _DocumentFieldLabels({
    required this.showSeries,
    required this.seriesLabel,
    required this.numberLabel,
    required this.issuedByLabel,
    required this.issuedAtLabel,
    required this.expiresAtLabel,
  });
}

class _DocumentSheetResult {
  final String type;
  final String title;

  final String? series;
  final String? number;
  final String? issuedBy;
  final DateTime? issuedAt;

  final String description;
  final DateTime? expiresAt;

  final String? fileName;
  final Uint8List? fileBytes;
  final bool shouldDelete;

  const _DocumentSheetResult._({
    required this.type,
    required this.title,
    required this.series,
    required this.number,
    required this.issuedBy,
    required this.issuedAt,
    required this.description,
    required this.expiresAt,
    required this.fileName,
    required this.fileBytes,
    required this.shouldDelete,
  });

  factory _DocumentSheetResult.save({
    required String type,
    required String title,
    String? series,
    String? number,
    String? issuedBy,
    DateTime? issuedAt,
    required String description,
    DateTime? expiresAt,
    String? fileName,
    Uint8List? fileBytes,
  }) {
    return _DocumentSheetResult._(
      type: type,
      title: title,
      series: series,
      number: number,
      issuedBy: issuedBy,
      issuedAt: issuedAt,
      description: description,
      expiresAt: expiresAt,
      fileName: fileName,
      fileBytes: fileBytes,
      shouldDelete: false,
    );
  }

  const _DocumentSheetResult.delete()
      : type = '',
        title = '',
        series = null,
        number = null,
        issuedBy = null,
        issuedAt = null,
        description = '',
        expiresAt = null,
        fileName = null,
        fileBytes = null,
        shouldDelete = true;
}