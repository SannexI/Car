import 'package:flutter/material.dart';

import '../state/ai_controller.dart';
import '../widgets/ai_assistant_actions_panel.dart';
import '../widgets/ai_input_bar.dart';
import '../widgets/ai_message_bubble.dart';

class AiAssistantPage extends StatefulWidget {
  const AiAssistantPage({super.key});

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  final AiController _controller = AiController();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  AiFastCommandMode _fastCommandMode = AiFastCommandMode.none;

  @override
  void initState() {
    super.initState();

    _controller.loadMessages().then((_) {
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? preset]) async {
    final rawText = (preset ?? _messageController.text).trim();

    if (rawText.isEmpty || _controller.isSending) {
      return;
    }

    final messageToSend = _buildMessageFromFastCommand(rawText);

    _messageController.clear();

    await _controller.sendMessage(messageToSend);

    if (!mounted) {
      return;
    }

    if (preset == null && _fastCommandMode != AiFastCommandMode.none) {
      setState(() {
        _fastCommandMode = AiFastCommandMode.none;
      });
    }

    _scrollToBottom();
  }

  Future<void> _reload() async {
    await _controller.reload();
    _scrollToBottom();
  }

  String _buildMessageFromFastCommand(String rawText) {
    final text = rawText.trim();

    switch (_fastCommandMode) {
      case AiFastCommandMode.expenseFuel:
        final parts = _splitFastCommandParts(text);

        if (parts.length >= 3) {
          final fuelType = parts[0];
          final liters = parts[1];
          final amount = parts[2];

          return 'добавить расход: заправка, $fuelType бензин, $liters литров на $amount';
        }

        return 'добавить расход: заправка, $text';

      case AiFastCommandMode.expenseService:
        return 'запиши сервис $text';

      case AiFastCommandMode.expenseOther:
        return 'добавь расход $text';

      case AiFastCommandMode.calendarService:
        final parts = _splitFastCommandParts(text);

        if (parts.length >= 2) {
          final title = parts[0];
          final date = parts[1];

          return 'напомни $title $date';
        }

        return 'запланируй ТО $text';

      case AiFastCommandMode.calendarCheck:
        return 'напомни проверить $text';

      case AiFastCommandMode.calendarOther:
        return 'добавь событие $text';

      case AiFastCommandMode.documentOsago:
        return 'добавь документ ОСАГО до $text';

      case AiFastCommandMode.documentCasco:
        return 'добавь документ КАСКО до $text';

      case AiFastCommandMode.documentLicense:
        return 'запиши права до $text';

      case AiFastCommandMode.documentSts:
        return 'добавь документ СТС до $text';

      case AiFastCommandMode.documentPts:
        return 'добавь документ ПТС до $text';

      case AiFastCommandMode.documentOther:
        return 'добавь документ $text';

      case AiFastCommandMode.diagnosticError:
        return 'запиши ошибку $text';

      case AiFastCommandMode.diagnosticProblem:
        return 'добавь проблему: $text';

      case AiFastCommandMode.diagnosticCritical:
        return 'добавь диагностику $text критично';

      case AiFastCommandMode.none:
      case AiFastCommandMode.expenseMenu:
      case AiFastCommandMode.calendarMenu:
      case AiFastCommandMode.documentMenu:
      case AiFastCommandMode.diagnosticMenu:
      case AiFastCommandMode.otherCommandsMenu:
        return text;
    }
  }

  List<String> _splitFastCommandParts(String text) {
    return text
        .split(RegExp(r'[,;]'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
  }

  void _setFastCommandMode(AiFastCommandMode mode) {
    setState(() {
      _fastCommandMode = mode;
    });
  }

  void _cancelFastCommandMode() {
    setState(() {
      _fastCommandMode = AiFastCommandMode.none;
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0D0D0D),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF101010),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _buildHeader(),
                    if (_controller.errorMessage != null)
                      _buildErrorBanner(_controller.errorMessage!),
                    Expanded(
                      child: _buildContent(),
                    ),
                    AiAssistantActionsPanel(
                      mode: _fastCommandMode,
                      onQuestionSelected: _sendMessage,
                      onModeChanged: _setFastCommandMode,
                      onCancelMode: _cancelFastCommandMode,
                    ),
                    AiInputBar(
                      controller: _messageController,
                      isSending: _controller.isSending,
                      onSend: () => _sendMessage(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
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
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0xFF2B6BFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI-помощник',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Помощник AiCar',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _controller.isLoading ? null : _reload,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.redAccent.withOpacity(0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.redAccent,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_controller.isLoading && _controller.messages.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_controller.messages.isEmpty) {
      return ListView(
        controller: _scrollController,
        padding: const EdgeInsets.all(18),
        children: const [
          SizedBox(height: 120),
          Icon(
            Icons.smart_toy_outlined,
            color: Colors.white24,
            size: 44,
          ),
          SizedBox(height: 14),
          Text(
            'Спросите AI-помощника про автомобиль',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Например: что проверить перед поездкой, что значит ошибка диагностики или какие расходы стоит посмотреть.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white38,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.all(14),
      itemCount: _controller.messages.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        return AiMessageBubble(
          message: _controller.messages[index],
        );
      },
    );
  }
}