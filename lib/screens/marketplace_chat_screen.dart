import 'package:flutter/material.dart';
import '../core/haptics.dart';
import '../core/service_locator.dart';
import '../models/advisory.dart' show ChatMessage, ChatSender;
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';

class MarketplaceChatScreen extends StatefulWidget {
  final String counterpartyName;
  final String contextLabel;

  const MarketplaceChatScreen({super.key, required this.counterpartyName, required this.contextLabel});

  @override
  State<MarketplaceChatScreen> createState() => _MarketplaceChatScreenState();
}

class _MarketplaceChatScreenState extends State<MarketplaceChatScreen> {
  final TextEditingController _controller = TextEditingController();
  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await ServiceLocator.marketplace.getConversation(widget.counterpartyName);
    setState(() {
      _isLoading = false;
      result.when(ok: (msgs) => _messages = msgs, error: (_) => _messages = []);
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() => _isSending = true);
    final result = await ServiceLocator.marketplace.sendMessage(widget.counterpartyName, text);
    setState(() {
      _isSending = false;
      result.when(ok: (msg) => _messages = [..._messages, msg], error: (_) {});
    });
    AppHaptics.tick();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.counterpartyName),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(widget.contextLabel, style: AppType.body(size: 11, color: AppColors.textOnDarkMuted)),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: AppColors.forest))
                : _messages.isEmpty
                    ? Center(
                        child: Text('Say hello to start the conversation', style: AppType.body(size: 13, color: AppColors.textSecondary)),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppSpace.lg),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) => _Bubble(message: _messages[index]),
                      ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.sm, AppSpace.lg, AppSpace.sm),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(hintText: 'Type a message...'),
                      style: AppType.body(size: 13),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  IconButton(
                    onPressed: _isSending ? null : _send,
                    style: IconButton.styleFrom(backgroundColor: AppColors.forest, foregroundColor: AppColors.textOnDark),
                    icon: const Icon(Icons.send, size: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isMe = message.sender == ChatSender.farmer;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.sm),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        decoration: BoxDecoration(
          color: isMe ? AppColors.forest : AppColors.white,
          border: isMe ? null : Border.all(color: AppColors.cardBorder, width: 0.75),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(message.text, style: AppType.body(size: 13, color: isMe ? AppColors.textOnDark : AppColors.textPrimary)),
      ),
    );
  }
}
