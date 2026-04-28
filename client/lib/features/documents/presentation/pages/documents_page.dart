import 'package:client/shared/widgets/drawer/app_drawer.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_bar/app_bottom_bar.dart';
import '../../../garage/presentation/pages/garage_page.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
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
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: _controller.documents.length,
                        itemBuilder: (context, index) {
                          return DocumentCard(
                            document: _controller.documents[index],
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
          onPressed: () {},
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
}