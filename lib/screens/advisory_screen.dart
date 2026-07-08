import 'package:flutter/material.dart';
import '../core/app_route.dart';
import '../core/service_locator.dart';
import '../models/advisory.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/skeleton.dart';

class AdvisoryScreen extends StatelessWidget {
  const AdvisoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Talk to an extension officer')),
      body: AsyncBuilder<List<ExtensionOfficer>>(
        load: () => ServiceLocator.advisory.listOfficers(),
        skeleton: const SkeletonList(count: 3),
        builder: (context, officers) {
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpace.lg),
            itemCount: officers.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpace.sm),
            itemBuilder: (context, index) {
              final officer = officers[index];
              return _OfficerRow(
                officer: officer,
                onTap: () => Navigator.of(context).push(
                  AppRoute.to(AdvisoryChatScreen(officer: officer)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _OfficerRow extends StatelessWidget {
  final ExtensionOfficer officer;
  final VoidCallback onTap;
  const _OfficerRow({required this.officer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: AppColors.parchmentDeep, shape: BoxShape.circle),
                    child: Icon(Icons.person_outline, color: AppColors.forest, size: 20),
                  ),
                  if (officer.isOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.verifiedText,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.white, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(officer.name, style: AppType.body(size: 13, weight: FontWeight.w500)),
                    Text('${officer.specialty} · ${officer.county}', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Row(
                children: [
                  Icon(Icons.star, size: 13, color: AppColors.clay),
                  const SizedBox(width: 2),
                  Text(officer.rating.toString(), style: AppType.data(size: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdvisoryChatScreen extends StatefulWidget {
  final ExtensionOfficer officer;
  const AdvisoryChatScreen({super.key, required this.officer});

  @override
  State<AdvisoryChatScreen> createState() => _AdvisoryChatScreenState();
}

class _AdvisoryChatScreenState extends State<AdvisoryChatScreen> {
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
    final result = await ServiceLocator.advisory.getConversation(widget.officer.name);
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
    final result = await ServiceLocator.advisory.sendMessage(widget.officer.name, text);
    setState(() {
      _isSending = false;
      result.when(ok: (msg) => _messages = [..._messages, msg], error: (_) {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.officer.name)),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: AppColors.forest))
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) => _MessageBubble(message: _messages[index]),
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
                      decoration: const InputDecoration(hintText: 'Describe the issue...'),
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

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isFarmer = message.sender == ChatSender.farmer;
    return Align(
      alignment: isFarmer ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.sm),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        decoration: BoxDecoration(
          color: isFarmer ? AppColors.forest : AppColors.white,
          border: isFarmer ? null : Border.all(color: AppColors.cardBorder, width: 0.75),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message.text,
          style: AppType.body(size: 13, color: isFarmer ? AppColors.textOnDark : AppColors.textPrimary),
        ),
      ),
    );
  }
}
