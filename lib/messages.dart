import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models.dart';
import 'services/api_service.dart';
import 'services/auth_provider.dart';
import 'services/consultation_provider.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';

class MessagesInboxScreen extends StatefulWidget {
  const MessagesInboxScreen({super.key});

  @override
  State<MessagesInboxScreen> createState() => _MessagesInboxScreenState();
}

class _MessagesInboxScreenState extends State<MessagesInboxScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ConsultationProvider>().loadConsultations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLawyer = context.watch<AuthProvider>().isLawyer;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
      ),
      body: Consumer<ConsultationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.consultations.isEmpty) {
            return const AppLoadingIndicator(
                message: 'Loading conversations...');
          }

          final conversations = provider.consultations
              .where((consultation) =>
                  !['cancelled', 'rejected'].contains(consultation.status))
              .toList();

          if (conversations.isEmpty) {
            return AppEmptyState(
              icon: Icons.chat_bubble_outline,
              title: provider.error == null
                  ? 'No conversations yet'
                  : 'Could not load messages',
              message: provider.error ??
                  'Your consultation conversations will appear here.',
              action: provider.error == null
                  ? null
                  : AppPrimaryButton(
                      label: 'Retry',
                      icon: Icons.refresh,
                      fullWidth: false,
                      onPressed: provider.loadConsultations,
                    ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadConsultations,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: conversations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final consultation = conversations[index];
                final otherName = isLawyer
                    ? (consultation.clientName?.trim().isNotEmpty == true
                        ? consultation.clientName!
                        : 'Client')
                    : (consultation.lawyer?.name ??
                        consultation.lawyerName ??
                        'Lawyer');
                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.borderLight),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Icon(
                        isLawyer ? Icons.person_outline : Icons.gavel,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(otherName,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${consultation.category} · ${consultation.getStatusLabel()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ChatScreen(
                          consultation: consultation,
                          participantName: otherName,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Consultation consultation;
  final String participantName;

  const ChatScreen({
    super.key,
    required this.consultation,
    required this.participantName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _api = ApiService();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  Timer? _pollTimer;
  bool _loading = true;
  bool _sending = false;
  bool _loadingMessages = false;
  String? _loadError;
  String? _sendError;

  String get _messagesPath =>
      'consultations/${widget.consultation.id}/messages/';

  @override
  void initState() {
    super.initState();
    _loadMessages(initial: true);
    _pollTimer =
        Timer.periodic(const Duration(seconds: 5), (_) => _loadMessages());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages({bool initial = false}) async {
    if (_loadingMessages) return;
    _loadingMessages = true;
    try {
      final lastTime = _messages.isEmpty || initial
          ? null
          : _messages.last.createdAt.toUtc().toIso8601String();
      final path = lastTime == null
          ? _messagesPath
          : '$_messagesPath?after=${Uri.encodeQueryComponent(lastTime)}';
      final data = await _api.getJson(path);
      final items = data['results'] as List<dynamic>? ?? [];
      final incoming = items
          .whereType<Map>()
          .map((item) => ChatMessage.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      if (!mounted) return;
      setState(() {
        if (initial) _messages.clear();
        final knownIds = _messages.map((message) => message.id).toSet();
        _messages.addAll(
            incoming.where((message) => !knownIds.contains(message.id)));
        _loadError = null;
        _loading = false;
      });
      if (initial && _messages.isNotEmpty) _scrollToLatest(jump: true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.toString();
          _loading = false;
        });
      }
    } finally {
      _loadingMessages = false;
    }
  }

  Future<void> _sendMessage() async {
    final body = _messageController.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _sendError = null;
    });
    try {
      final data = await _api.postJson(_messagesPath, {'body': body});
      final message = ChatMessage.fromJson(data);
      if (!mounted) return;
      setState(() {
        _messages.add(message);
        _messageController.clear();
        _sending = false;
      });
      _scrollToLatest();
    } catch (error) {
      if (mounted) {
        setState(() {
          _sending = false;
          _sendError = error.toString();
        });
      }
    }
  }

  void _scrollToLatest({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      if (jump) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _timeLabel(DateTime date) {
    final now = DateTime.now();
    final time =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return time;
    }
    return '${date.day}/${date.month} $time';
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().user?.id ?? '';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.participantName,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              'Consultation · ${widget.consultation.category}',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList(userId)),
          _buildComposer(),
        ],
      ),
    );
  }

  Widget _buildMessageList(String userId) {
    if (_loading) {
      return const AppLoadingIndicator(message: 'Loading messages...');
    }
    if (_loadError != null && _messages.isEmpty) {
      return AppEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Messages unavailable',
        message: _loadError!,
        action: AppPrimaryButton(
          label: 'Retry',
          icon: Icons.refresh,
          fullWidth: false,
          onPressed: () => _loadMessages(initial: true),
        ),
      );
    }
    if (_messages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.forum_outlined, size: 44, color: AppColors.textLight),
              SizedBox(height: 12),
              Text('Start the conversation',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 4),
              Text(
                  'Messages are shared only with the consultation participants.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMedium)),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadMessages(initial: true),
      child: ListView.builder(
        controller: _scrollController,
        reverse: true,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          final message = _messages[_messages.length - index - 1];
          final isMine = message.senderId == userId;
          return _MessageBubble(
            message: message,
            isMine: isMine,
            timeLabel: _timeLabel(message.createdAt),
          );
        },
      ),
    );
  }

  Widget _buildComposer() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: const Border(top: BorderSide(color: AppColors.borderLight)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_sendError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(_sendError!,
                    style:
                        const TextStyle(color: AppColors.error, fontSize: 12)),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 4000,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) {
                    if (_sendError != null) setState(() => _sendError = null);
                  },
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: 'Write a message',
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.backgroundLight,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Send message',
                onPressed: _sending ? null : _sendMessage,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textWhite,
                  fixedSize: const Size(48, 48),
                ),
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded, size: 20),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMine;
  final String timeLabel;

  const _MessageBubble({
    required this.message,
    required this.isMine,
    required this.timeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final background = isMine ? AppColors.primary : AppColors.backgroundWhite;
    final foreground = isMine ? AppColors.textWhite : AppColors.textDark;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isMine)
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(message.senderName,
                      style: Theme.of(context).textTheme.labelSmall),
                ),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isMine ? 18 : 4),
                    bottomRight: Radius.circular(isMine ? 4 : 18),
                  ),
                  border:
                      isMine ? null : Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(message.body,
                        style: TextStyle(color: foreground, height: 1.35)),
                    const SizedBox(height: 4),
                    Text(timeLabel,
                        style: TextStyle(
                          color: isMine ? Colors.white70 : AppColors.textLight,
                          fontSize: 10,
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
