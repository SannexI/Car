import 'package:client/shared/widgets/drawer/app_drawer.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../garage/presentation/pages/garage_page.dart';
import '../../domain/entities/document_item.dart';
import '../state/documents_controller.dart';
import '../widgets/document_card.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  final DocumentsController _controller = DocumentsController();

  @override
  void initState() {
    super.initState();
    _controller.loadDocuments();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
                                  onTap: () => _showEditDocumentSheet(document),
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
          onPressed: _showAddDocumentSheet,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Добавить документ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddDocumentSheet() async {
    final result = await _showDocumentSheet(
      title: 'Добавить документ',
      initialType: 'insurance',
      initialTitle: '',
      initialDescription: '',
      initialExpiresAt: null,
      initialFileUrl: '',
      canDelete: false,
    );

    if (result == null || result.shouldDelete) {
      return;
    }

    _controller.addDocument(
      type: result.type,
      title: result.title,
      description: result.description,
      expiresAt: result.expiresAt,
      fileUrl: result.fileUrl,
    );
  }

  Future<void> _showEditDocumentSheet(DocumentItem document) async {
    final result = await _showDocumentSheet(
      title: 'Редактировать документ',
      initialType: document.type,
      initialTitle: document.title,
      initialDescription: document.description,
      initialExpiresAt: document.expiresAt,
      initialFileUrl: document.fileUrl ?? '',
      canDelete: true,
    );

    if (result == null) {
      return;
    }

    if (result.shouldDelete) {
      _controller.deleteDocument(document.id);
      return;
    }

    _controller.updateDocument(
      id: document.id,
      type: result.type,
      title: result.title,
      description: result.description,
      expiresAt: result.expiresAt,
      fileUrl: result.fileUrl,
    );
  }

  Future<_DocumentSheetResult?> _showDocumentSheet({
    required String title,
    required String initialType,
    required String initialTitle,
    required String initialDescription,
    required DateTime? initialExpiresAt,
    required String initialFileUrl,
    required bool canDelete,
  }) async {
    final titleController = TextEditingController(text: initialTitle);
    final descriptionController = TextEditingController(text: initialDescription);
    final fileUrlController = TextEditingController(text: initialFileUrl);

    String selectedType = initialType;
    DateTime? selectedExpiresAt = initialExpiresAt;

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
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _documentTypeChip(
                          title: 'Страховка',
                          value: 'insurance',
                          selectedType: selectedType,
                          onTap: () {
                            setModalState(() {
                              selectedType = 'insurance';
                            });
                          },
                        ),
                        _documentTypeChip(
                          title: 'ПТС',
                          value: 'pts',
                          selectedType: selectedType,
                          onTap: () {
                            setModalState(() {
                              selectedType = 'pts';
                            });
                          },
                        ),
                        _documentTypeChip(
                          title: 'Права',
                          value: 'license',
                          selectedType: selectedType,
                          onTap: () {
                            setModalState(() {
                              selectedType = 'license';
                            });
                          },
                        ),
                        _documentTypeChip(
                          title: 'Сервис',
                          value: 'service',
                          selectedType: selectedType,
                          onTap: () {
                            setModalState(() {
                              selectedType = 'service';
                            });
                          },
                        ),
                        _documentTypeChip(
                          title: 'Другое',
                          value: 'other',
                          selectedType: selectedType,
                          onTap: () {
                            setModalState(() {
                              selectedType = 'other';
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  _sheetTextField(
                    controller: titleController,
                    hint: 'Название',
                  ),

                  const SizedBox(height: 10),

                  _sheetTextField(
                    controller: descriptionController,
                    hint: 'Описание',
                    maxLines: 2,
                  ),

                  const SizedBox(height: 14),

                  InkWell(
                    borderRadius: BorderRadius.circular(12),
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
                              selectedExpiresAt == null
                                  ? 'Срок действия не указан'
                                  : '${selectedExpiresAt!.day.toString().padLeft(2, '0')}.${selectedExpiresAt!.month.toString().padLeft(2, '0')}.${selectedExpiresAt!.year}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),

                          if (selectedExpiresAt != null)
                            GestureDetector(
                              onTap: () {
                                setModalState(() {
                                  selectedExpiresAt = null;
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

                  const SizedBox(height: 10),

                  _sheetTextField(
                    controller: fileUrlController,
                    hint: 'Файл / ссылка / путь',
                  ),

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
                            titleController: titleController,
                            descriptionController: descriptionController,
                            fileUrlController: fileUrlController,
                            selectedExpiresAt: selectedExpiresAt,
                          ),
                        ),
                      ],
                    )
                  else
                    _saveDocumentButton(
                      sheetContext: sheetContext,
                      selectedType: selectedType,
                      titleController: titleController,
                      descriptionController: descriptionController,
                      fileUrlController: fileUrlController,
                      selectedExpiresAt: selectedExpiresAt,
                    ),
                ],
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
    fileUrlController.dispose();

    return result;
  }

  Widget _saveDocumentButton({
    required BuildContext sheetContext,
    required String selectedType,
    required TextEditingController titleController,
    required TextEditingController descriptionController,
    required TextEditingController fileUrlController,
    required DateTime? selectedExpiresAt,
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
          final documentTitle = titleController.text.trim();

          if (documentTitle.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Введите название документа'),
              ),
            );
            return;
          }

          Navigator.pop(
            sheetContext,
            _DocumentSheetResult.save(
              type: selectedType,
              title: documentTitle,
              description: descriptionController.text.trim().isEmpty
                  ? 'Документ автомобиля'
                  : descriptionController.text.trim(),
              expiresAt: selectedExpiresAt,
              fileUrl: fileUrlController.text.trim().isEmpty
                  ? null
                  : fileUrlController.text.trim(),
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

  Widget _documentTypeChip({
    required String title,
    required String value,
    required String selectedType,
    required VoidCallback onTap,
  }) {
    final isSelected = selectedType == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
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
}

class _DocumentSheetResult {
  final String type;
  final String title;
  final String description;
  final DateTime? expiresAt;
  final String? fileUrl;
  final bool shouldDelete;

  const _DocumentSheetResult._({
    required this.type,
    required this.title,
    required this.description,
    required this.expiresAt,
    required this.fileUrl,
    required this.shouldDelete,
  });

  factory _DocumentSheetResult.save({
    required String type,
    required String title,
    required String description,
    DateTime? expiresAt,
    String? fileUrl,
  }) {
    return _DocumentSheetResult._(
      type: type,
      title: title,
      description: description,
      expiresAt: expiresAt,
      fileUrl: fileUrl,
      shouldDelete: false,
    );
  }

  const _DocumentSheetResult.delete()
      : type = '',
        title = '',
        description = '',
        expiresAt = null,
        fileUrl = null,
        shouldDelete = true;
}