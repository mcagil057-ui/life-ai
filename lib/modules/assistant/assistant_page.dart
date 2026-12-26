import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/chat_message.dart';
import '../../core/theme/app_theme.dart';
import 'ai_service_provider.dart';

class _Conversation {
  _Conversation(
      {required this.id, required this.title, required this.messages});

  final String id;
  String title;
  final List<ChatMessage> messages;
}

class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  late final List<_Conversation> _conversations;
  late String _activeId;
  bool _isThinking = false;

  @override
  void initState() {
    super.initState();
    final first = _newConversation();
    _conversations = [first];
    _activeId = first.id;
  }

  _Conversation _newConversation() {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    return _Conversation(
      id: id,
      title: 'Yeni sohbet',
      messages: [
        ChatMessage(
          text: 'Merhaba! Bugün senin için ne yapabilirim?',
          role: ChatRole.assistant,
          createdAt: DateTime.now(),
        ),
      ],
    );
  }

  _Conversation get _active =>
      _conversations.firstWhere((conversation) => conversation.id == _activeId);

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startConversation() {
    final conversation = _newConversation();
    setState(() {
      _conversations.insert(0, conversation);
      _activeId = conversation.id;
    });
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isThinking) return;

    _inputController.clear();
    final conversation = _active;
    setState(() {
      if (conversation.title == 'Yeni sohbet') {
        conversation.title =
            text.length > 28 ? '${text.substring(0, 28)}…' : text;
      }
      conversation.messages.add(ChatMessage(
        text: text,
        role: ChatRole.user,
        createdAt: DateTime.now(),
      ));
      _isThinking = true;
    });
    _scrollToBottom();

    try {
      final response = await ref.read(aiServiceProvider).reply(
            history: List.unmodifiable(conversation.messages),
            userMessage: text,
          );
      if (!mounted) return;
      setState(() {
        conversation.messages.add(ChatMessage(
          text: response,
          role: ChatRole.assistant,
          createdAt: DateTime.now(),
        ));
        _isThinking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        conversation.messages.add(ChatMessage(
          text: 'Yanıt alınamadı. Lütfen tekrar dene.',
          role: ChatRole.assistant,
          createdAt: DateTime.now(),
        ));
        _isThinking = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showHistory() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: 360,
          child: _HistoryPanel(
            conversations: _conversations,
            activeId: _activeId,
            onSelect: (conversation) {
              setState(() => _activeId = conversation.id);
              Navigator.pop(context);
            },
            onNew: () {
              _startConversation();
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 820;
      return Padding(
        padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 20, wide ? 28 : 16, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (wide) ...[
            SizedBox(
              width: 220,
              child: _HistoryPanel(
                conversations: _conversations,
                activeId: _activeId,
                onSelect: (conversation) =>
                    setState(() => _activeId = conversation.id),
                onNew: _startConversation,
              ),
            ),
            const SizedBox(width: 20),
          ],
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(children: [
                  _ChatHeader(
                    title: _active.title,
                    wide: wide,
                    onHistory: _showHistory,
                    onNew: _startConversation,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount:
                          _active.messages.length + (_isThinking ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (_isThinking && index == _active.messages.length) {
                          return const _ThinkingBubble();
                        }
                        return _MessageBubble(message: _active.messages[index]);
                      },
                    ),
                  ),
                  _Composer(
                    controller: _inputController,
                    isThinking: _isThinking,
                    onSend: _sendMessage,
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'LIFE AI demo yanıtları hata içerebilir.',
                    style: TextStyle(color: AppColors.muted, fontSize: 10),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.title,
    required this.wide,
    required this.onHistory,
    required this.onNew,
  });

  final String title;
  final bool wide;
  final VoidCallback onHistory;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) => Row(children: [
        if (!wide)
          IconButton(
            tooltip: 'Sohbet geçmişi',
            onPressed: onHistory,
            icon: const Icon(Icons.history_rounded),
          ),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('AI ASİSTAN',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4)),
            const SizedBox(height: 3),
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ]),
        ),
        const _DemoPill(),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Yeni sohbet',
          onPressed: onNew,
          icon: const Icon(Icons.add_rounded),
        ),
      ]);
}

class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({
    required this.conversations,
    required this.activeId,
    required this.onSelect,
    required this.onNew,
  });

  final List<_Conversation> conversations;
  final String activeId;
  final ValueChanged<_Conversation> onSelect;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
                child: Text('Sohbetler',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700))),
            IconButton(
                tooltip: 'Yeni sohbet',
                onPressed: onNew,
                icon: const Icon(Icons.add_rounded, size: 20)),
          ]),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.builder(
              itemCount: conversations.length,
              itemBuilder: (context, index) {
                final conversation = conversations[index];
                final selected = conversation.id == activeId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Material(
                    color: selected
                        ? AppColors.accent.withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      leading: const Icon(Icons.chat_bubble_outline_rounded,
                          size: 17, color: AppColors.muted),
                      title: Text(conversation.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              color:
                                  selected ? Colors.white : AppColors.muted)),
                      onTap: () => onSelect(conversation),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final fromUser = message.role == ChatRole.user;
    return Align(
      alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth:
                MediaQuery.sizeOf(context).width * (fromUser ? 0.72 : 0.82)),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!fromUser) ...[
                Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.auto_awesome_rounded,
                        size: 16, color: AppColors.accent)),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: fromUser ? AppColors.accent : AppColors.card,
                    border:
                        fromUser ? null : Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(17),
                      topRight: const Radius.circular(17),
                      bottomLeft: Radius.circular(fromUser ? 17 : 5),
                      bottomRight: Radius.circular(fromUser ? 5 : 17),
                    ),
                  ),
                  child: Text(message.text,
                      style: const TextStyle(fontSize: 13, height: 1.45)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble();
  @override
  Widget build(BuildContext context) => const Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(bottom: 13, left: 38),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 9),
            Text('Düşünüyor…',
                style: TextStyle(color: AppColors.muted, fontSize: 12)),
          ]),
        ),
      );
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.isThinking,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isThinking;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            IconButton(
              tooltip: 'Dosya ekleme demo aşamasında',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Fotoğraf ve belge ekleme sonraki aşamada eklenecek.'))),
              icon: const Icon(Icons.add_circle_outline_rounded,
                  color: AppColors.muted),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: const InputDecoration(
                    hintText: 'Mesajını yaz…',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12)),
              ),
            ),
            const SizedBox(width: 7),
            SizedBox(
              width: 42,
              height: 42,
              child: FilledButton(
                key: const ValueKey('assistant-send'),
                onPressed: isThinking ? null : onSend,
                style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13))),
                child: const Icon(Icons.arrow_upward_rounded, size: 19),
              ),
            ),
          ]),
        ),
      );
}

class _DemoPill extends StatelessWidget {
  const _DemoPill();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
            color: AppColors.mint.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20)),
        child: const Text('DEMO',
            style: TextStyle(
                color: AppColors.mint,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8)),
      );
}
