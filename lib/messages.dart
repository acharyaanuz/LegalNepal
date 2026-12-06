import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final UnreadMessageManager _unreadManager = UnreadMessageManager();

  @override
  void initState() {
    super.initState();
    _unreadManager.init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ConsultationProvider>().loadConsultations();
    });
  }

  int get _totalUnreadCount {
    final provider = context.read<ConsultationProvider>();
    int count = 0;
    for (final consultation in provider.consultations) {
      if (!['cancelled', 'rejected'].contains(consultation.status)) {
        count += _unreadManager.getUnreadCount(consultation.id);
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final isLawyer = context.watch<AuthProvider>().isLawyer;
    final totalUnread = _totalUnreadCount;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Messages'),
            if (totalUnread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  totalUnread > 99 ? '99+' : totalUnread.toString(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
            ],
          ],
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
      ),
      body: Consumer<ConsultationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.consultations.isEmpty) {
            return const AppLoadingIndicator(message: 'Loading conversations...');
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
            onRefresh: () async {
              await provider.loadConsultations();
              _unreadManager.init();
            },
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
                final unreadCount = _unreadManager.getUnreadCount(consultation.id);
                final isUnread = unreadCount > 0;
                final lastMessage = _getLastMessagePreview(consultation);
                final lastMessageTime = _getLastMessageTime(consultation);

                return _ConversationTile(
                  consultation: consultation,
                  otherName: otherName,
                  isLawyer: isLawyer,
                  unreadCount: unreadCount,
                  isUnread: isUnread,
                  lastMessagePreview: lastMessage,
                  lastMessageTime: lastMessageTime,
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    await _unreadManager.markAsRead(consultation.id);
                    if (!mounted) return;
                    navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatScreen(
                          consultation: consultation,
                          participantName: otherName,
                          unreadManager: _unreadManager,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  String? _getLastMessagePreview(Consultation consultation) {
    // In a real implementation, this would come from the API
    // For now, return a placeholder or null
    return null;
  }

  DateTime? _getLastMessageTime(Consultation consultation) {
    // In a real implementation, this would come from the API
    return consultation.updatedAt ?? consultation.createdAt;
  }
}

class _ConversationTile extends StatelessWidget {
  final Consultation consultation;
  final String otherName;
  final bool isLawyer;
  final int unreadCount;
  final bool isUnread;
  final String? lastMessagePreview;
  final DateTime? lastMessageTime;
  final VoidCallback onTap;

  const _ConversationTile({
    required this.consultation,
    required this.otherName,
    required this.isLawyer,
    required this.unreadCount,
    required this.isUnread,
    required this.lastMessagePreview,
    required this.lastMessageTime,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = consultation.getStatusColor();
    final statusLabel = consultation.getStatusLabel();

    return Card(
      elevation: 0,
      color: isUnread ? AppColors.primary.withValues(alpha: 0.04) : AppColors.backgroundWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isUnread ? AppColors.primary.withValues(alpha: 0.3) : AppColors.borderLight,
          width: isUnread ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage: consultation.lawyer?.avatarUrl.isNotEmpty == true
                    ? NetworkImage(consultation.lawyer!.avatarUrl)
                    : null,
                child: consultation.lawyer?.avatarUrl.isEmpty ?? true
                    ? Icon(
                        isLawyer ? Icons.person_outline : Icons.gavel,
                        color: AppColors.primary,
                        size: 24,
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            otherName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                  color: isUnread ? AppColors.textDark : AppColors.textDark,
                                ),
                          ),
                        ),
                        if (lastMessageTime != null)
                          Text(
                            _formatTime(lastMessageTime!),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: isUnread ? AppColors.primary : AppColors.textLight,
                                  fontWeight: isUnread ? FontWeight.w600 : FontWeight.normal,
                                ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lastMessagePreview ?? 'Consultation · ${consultation.category}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: isUnread ? AppColors.textDark : AppColors.textMedium,
                                  fontWeight: isUnread ? FontWeight.w500 : FontWeight.normal,
                                ),
                          ),
                        ),
                        if (isUnread && unreadCount > 0)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              unreadCount > 99 ? '99+' : unreadCount.toString(),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textWhite,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    final time = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    if (difference == 0) return time;
    if (difference < 7) return '${_dayName(date.weekday)} $time';
    return '${date.day}/${date.month} $time';
  }

  String _dayName(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[weekday - 1];
  }
}

class ChatScreen extends StatefulWidget {
  final Consultation consultation;
  final String participantName;
  final UnreadMessageManager unreadManager;

  const ChatScreen({
    super.key,
    required this.consultation,
    required this.participantName,
    required this.unreadManager,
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
  bool _isTyping = false;
  Timer? _typingTimer;
  String? _participantStatus; // 'online', 'offline', 'typing'

  String get _messagesPath =>
      'consultations/${widget.consultation.id}/messages/';

  @override
  void initState() {
    super.initState();
    _loadMessages(initial: true);
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _loadMessages());
    _markMessagesAsRead();
  }

  Future<void> _markMessagesAsRead() async {
    await widget.unreadManager.markAsRead(widget.consultation.id);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _typingTimer?.cancel();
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

  void _onMessageChanged(String text) {
    if (_sendError != null) setState(() => _sendError = null);
    // Simulate typing indicator
    _setTyping(true);
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () => _setTyping(false));
  }

  void _setTyping(bool typing) {
    if (_isTyping != typing) {
      setState(() => _isTyping = typing);
    }
  }

  Future<void> _sendMessage() async {
    final body = _messageController.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _sendError = null;
      _isTyping = false;
    });
    _typingTimer?.cancel();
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
    final time = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return time;
    }
    return '${date.day}/${date.month} $time';
  }

  String _dateLabel(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
      return 'Yesterday';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().user?.id ?? '';
    final isOnline = _participantStatus == 'online';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.participantName,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            Row(
              children: [
                Text(
                  'Consultation · ${widget.consultation.category}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                if (isOnline) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showOptions(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList(userId)),
          if (_isTyping) _buildTypingIndicator(),
          _buildComposer(),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${widget.participantName} is typing...',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMedium,
                  fontStyle: FontStyle.italic,
                ),
          ),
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.forum_outlined, size: 44, color: AppColors.textLight),
              const SizedBox(height: 12),
              const Text('Start the conversation',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                  'Messages are shared only with the consultation participants.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMedium)),
            ],
          ),
        ),
      );
    }

    // Group messages by date
    final groupedMessages = <String, List<ChatMessage>>{};
    for (final message in _messages) {
      final dateKey = _dateLabel(message.createdAt);
      groupedMessages.putIfAbsent(dateKey, () => []).add(message);
    }

    return RefreshIndicator(
      onRefresh: () => _loadMessages(initial: true),
      child: ListView.builder(
        controller: _scrollController,
        reverse: true,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        itemCount: groupedMessages.length,
        itemBuilder: (context, groupIndex) {
          final dateKeys = groupedMessages.keys.toList();
          final dateKey = dateKeys[groupIndex];
          final messages = groupedMessages[dateKey]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date separator
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      dateKey,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textMedium,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),
              ),
              // Messages for this date
              ...messages.asMap().entries.map((entry) {
                final index = entry.key;
                final message = entry.value;
                final isMine = message.senderId == userId;
                final showSenderName = !isMine && (index == 0 || messages[index - 1].senderId != message.senderId);
                return _MessageBubble(
                  message: message,
                  isMine: isMine,
                  timeLabel: _timeLabel(message.createdAt),
                  showSenderName: showSenderName,
                  senderName: message.senderName,
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildComposer() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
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
                    style: const TextStyle(color: AppColors.error, fontSize: 12)),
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
                  onChanged: _onMessageChanged,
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
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide(color: AppColors.primary, width: 1),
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

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('View Profile'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to lawyer profile
              },
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Report Conversation'),
              onTap: () {
                Navigator.pop(context);
                // Show report dialog
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text('Clear Chat History', style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(context);
                _showClearChatDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showClearChatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat History?'),
        content: const Text('This will remove all messages from your device. The other participant will still see the conversation.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                Navigator.pop(context);
                setState(() => _messages.clear());
                // In a real implementation, this would call an API
              },
              child: const Text('Clear')),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMine;
  final String timeLabel;
  final bool showSenderName;
  final String senderName;

  const _MessageBubble({
    required this.message,
    required this.isMine,
    required this.timeLabel,
    required this.showSenderName,
    required this.senderName,
  });

  @override
  Widget build(BuildContext context) {
    final background = isMine ? AppColors.primary : AppColors.backgroundWhite;
    final foreground = isMine ? AppColors.textWhite : AppColors.textDark;
    final timeColor = isMine ? Colors.white70 : AppColors.textLight;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Icon(Icons.gavel, size: 12, color: AppColors.primary),
            ),
            const SizedBox(width: 6),
          ] else
            const SizedBox(width: 40), // Space for alignment
          Flexible(
            child: Column(
              crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMine && showSenderName)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 2),
                    child: Text(
                      senderName,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textMedium,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isMine ? 18 : 4),
                      bottomRight: Radius.circular(isMine ? 4 : 18),
                    ),
                    border: isMine
                        ? null
                        : Border.all(color: AppColors.borderLight, width: 0.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(message.body,
                          style: TextStyle(color: foreground, height: 1.35)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(timeLabel,
                              style: TextStyle(
                                color: timeColor,
                                fontSize: 10,
                              )),
                          if (isMine) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.done_all,
                              size: 12,
                              color: Colors.white70,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isMine) ...[
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.primary.withValues(alpha: 0.2),
              child: Icon(Icons.person, size: 12, color: AppColors.primary),
            ),
          ] else
            const SizedBox(width: 40),
        ],
      ),
    );
  }
}

/// Manages unread message counts using SharedPreferences
class UnreadMessageManager {
  static const _prefsKey = 'unread_message_counts';
  late SharedPreferences _prefs;
  Map<String, int> _unreadCounts = {};

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final jsonString = _prefs.getString(_prefsKey);
    if (jsonString != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(jsonString);
        _unreadCounts = decoded.map((k, v) => MapEntry(k, v as int));
      } catch (_) {
        _unreadCounts = {};
      }
    }
  }

  int getUnreadCount(String consultationId) {
    return _unreadCounts[consultationId] ?? 0;
  }

  Future<void> incrementUnread(String consultationId) async {
    final current = _unreadCounts[consultationId] ?? 0;
    _unreadCounts[consultationId] = current + 1;
    await _save();
  }

  Future<void> markAsRead(String consultationId) async {
    if (_unreadCounts[consultationId] != null && _unreadCounts[consultationId]! > 0) {
      _unreadCounts[consultationId] = 0;
      await _save();
    }
  }

  Future<void> setUnreadCount(String consultationId, int count) async {
    _unreadCounts[consultationId] = count;
    await _save();
  }

  Future<void> _save() async {
    await _prefs.setString(_prefsKey, jsonEncode(_unreadCounts));
  }

  // Call this when new messages arrive from polling
  Future<void> handleNewMessages(String consultationId, int newMessageCount) async {
    if (newMessageCount > 0) {
      await incrementUnread(consultationId);
    }
  }
}