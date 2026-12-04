import 'package:flutter/material.dart';
import 'models.dart';
import 'services/api_service.dart';
import 'theme.dart';

class ClientAssistantScreen extends StatefulWidget {
  final String? initialMessage;

  const ClientAssistantScreen({super.key, this.initialMessage});

  @override
  State<ClientAssistantScreen> createState() => _ClientAssistantScreenState();
}

class _ClientAssistantScreenState extends State<ClientAssistantScreen> {
  final _composer = TextEditingController();
  final _scroll = ScrollController();
  final _api = ApiService();
  final List<_AssistantMessage> _messages = [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final initialMessage = widget.initialMessage?.trim() ?? '';
    if (initialMessage.isNotEmpty) {
      _composer.text = initialMessage.length > 3000
          ? initialMessage.substring(0, 3000)
          : initialMessage;
    }
    _messages.add(const _AssistantMessage(
      text:
          'Tell me what kind of legal issue you are dealing with. I can help identify a practice area and suggest verified lawyers.',
      fromAssistant: true,
    ));
  }

  @override
  void dispose() {
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _composer.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _messages.add(_AssistantMessage(text: text, fromAssistant: false));
      _sending = true;
      _composer.clear();
    });
    _scrollToBottom();
    try {
      final result = await _api.postJson(
        'assistant/chat/',
        {'message': text},
        timeout: const Duration(seconds: 130),
      );
      final recommendations =
          (result['recommendations'] as List<dynamic>? ?? [])
              .whereType<Map>()
              .map((item) => Lawyer.fromJson(Map<String, dynamic>.from(item)))
              .toList();
      if (!mounted) return;
      setState(() => _messages.add(_AssistantMessage(
            text: result['reply']?.toString() ??
                'Here are some possible matches.',
            fromAssistant: true,
            category: result['category']?.toString(),
            lawyers: recommendations,
          )));
    } catch (error) {
      if (!mounted) return;
      final message = error is ApiException
          ? error.message
          : 'I could not connect just now. Check your connection and try again.';
      setState(() => _messages.add(_AssistantMessage(
            text: message,
            fromAssistant: true,
            isError: true,
          )));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find the right lawyer'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          color: const Color(0xFFEAF3F8),
          child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.privacy_tip_outlined,
                    size: 18, color: AppColors.primary),
                SizedBox(width: 9),
                Expanded(
                    child: Text(
                  'Your description is sent through OpenRouter to an AI model to suggest lawyers. Avoid sharing names, addresses, or other private details. LegalNepal does not save this chat; OpenRouter and the selected model provider may process it under their privacy terms.',
                  style: TextStyle(
                      fontSize: 12, height: 1.35, color: AppColors.textDark),
                )),
              ]),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            itemCount: _messages.length + (_sending ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _messages.length) return const _TypingBubble();
              return _MessageBubble(message: _messages[index]);
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: TextField(
                  controller: _composer,
                  minLines: 1,
                  maxLines: 5,
                  maxLength: 3000,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Describe your legal issue…',
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 13),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide:
                            const BorderSide(color: AppColors.borderLight)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide:
                            const BorderSide(color: AppColors.borderLight)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _sending ? null : _send,
                tooltip: 'Send message',
                icon: const Icon(Icons.send_rounded),
                style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _AssistantMessage {
  final String text;
  final bool fromAssistant;
  final bool isError;
  final String? category;
  final List<Lawyer> lawyers;

  const _AssistantMessage({
    required this.text,
    required this.fromAssistant,
    this.isError = false,
    this.category,
    this.lawyers = const [],
  });
}

class _MessageBubble extends StatelessWidget {
  final _AssistantMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final align = message.fromAssistant
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.end;
    final color = message.fromAssistant ? Colors.white : AppColors.primary;
    final textColor = message.fromAssistant ? AppColors.textDark : Colors.white;
    return Column(crossAxisAlignment: align, children: [
      Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .84),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: message.isError ? const Color(0xFFFFF1F0) : color,
          borderRadius: BorderRadius.circular(18),
          border: message.fromAssistant
              ? Border.all(color: AppColors.borderLight)
              : null,
        ),
        child: Text(message.text,
            style: TextStyle(
                color: message.isError ? AppColors.error : textColor,
                height: 1.4)),
      ),
      if (message.fromAssistant && message.category != null)
        Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Chip(
                  avatar: const Icon(Icons.gavel, size: 16),
                  label: Text(message.category!),
                  visualDensity: VisualDensity.compact),
            )),
      ...message.lawyers.map((lawyer) => _RecommendationCard(lawyer: lawyer)),
      const SizedBox(height: 10),
    ]);
  }
}

class _RecommendationCard extends StatelessWidget {
  final Lawyer lawyer;
  const _RecommendationCard({required this.lawyer});

  @override
  Widget build(BuildContext context) {
    final practice = lawyer.practiceAreas?.join(' · ').trim();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: .1),
              child: Text(
                  lawyer.name.isEmpty ? 'L' : lawyer.name[0].toUpperCase(),
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold))),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(lawyer.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                    practice == null || practice.isEmpty
                        ? lawyer.specialization
                        : practice,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMedium)),
              ])),
          if (lawyer.verified)
            const Tooltip(
                message: 'Verified lawyer',
                child:
                    Icon(Icons.verified, color: AppColors.secondary, size: 20)),
        ]),
        const SizedBox(height: 10),
        Text(
            '${lawyer.location}  ·  ${lawyer.experienceYears} years experience',
            style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
        const SizedBox(height: 10),
        SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/consultations',
                  arguments: {'preSelectedLawyer': lawyer}),
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Request a consultation'),
            )),
      ]),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();
  @override
  Widget build(BuildContext context) => const Align(
        alignment: Alignment.centerLeft,
        child: Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Card(
                child: Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2))))),
      );
}
