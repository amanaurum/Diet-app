import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/env.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../providers/coach_provider.dart';

// ── Coach Screen ──────────────────────────────────────────────────────────────

class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ── Send message ──────────────────────────────────────────────────────────

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final isLoading = ref.read(coachLoadingProvider);
    if (isLoading) return;

    HapticFeedback.lightImpact();

    _inputCtrl.clear();
    _focusNode.unfocus();

    // Add user message to list
    ref.read(messagesProvider.notifier).addUserMessage(trimmed);
    _scrollToBottom();

    // Mark loading
    ref.read(coachLoadingProvider.notifier).state = true;

    try {
      final conversationId = ref.read(conversationIdProvider);
      final coachService = ref.read(coachServiceProvider);

      final reply = await coachService.sendMessage(
        message: trimmed,
        conversationId: conversationId,
      );

      // Persist conversation id from first response
      if (reply.conversationId != null) {
        ref.read(conversationIdProvider.notifier).state = reply.conversationId;
      }

      ref.read(messagesProvider.notifier).addAssistantMessage(
            content: reply.reply,
            quickSuggestions: reply.quickSuggestions,
          );
      unawaited(awardXP(ref, 'coach_session'));
    } catch (_) {
      ref.read(messagesProvider.notifier).addAssistantMessage(
            content:
                "I'm having trouble connecting. Please check your internet connection.",
          );
    } finally {
      ref.read(coachLoadingProvider.notifier).state = false;
      _scrollToBottom();
    }
  }

  void _startNewChat() {
    ref.read(conversationIdProvider.notifier).state = null;
    ref.read(messagesProvider.notifier).clear();
    Navigator.of(context).pop(); // close drawer
    HapticFeedback.lightImpact();
  }

  Future<void> _loadConversation(String conversationId) async {
    Navigator.of(context).pop(); // close drawer
    HapticFeedback.lightImpact();

    ref.read(conversationIdProvider.notifier).state = conversationId;
    ref.read(messagesProvider.notifier).clear();

    try {
      final dio = ref.read(coachDioProvider);
      final response = await dio.get(
        '${Env.backendUrl}/coach/conversations/$conversationId/messages',
      );
      final msgs = response.data as List<dynamic>;
      final notifier = ref.read(messagesProvider.notifier);
      for (final m in msgs) {
        final role = m['role'] as String;
        final content = m['content'] as String;
        if (role == 'user') {
          notifier.addUserMessage(content);
        } else {
          notifier.addAssistantMessage(content: content);
        }
      }
    } catch (_) {
      // If loading fails, user can still continue the conversation
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesProvider);
    final isLoading = ref.watch(coachLoadingProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: _buildAppBar(),
      endDrawer: _ConversationHistoryDrawer(
        onSelectConversation: _loadConversation,
        onNewChat: _startNewChat,
      ),
      body: Column(
        children: [
          // Chat messages list
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              reverse: true,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              itemCount: messages.length + (isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                // Loading indicator at index 0 when reversed
                if (isLoading && index == 0) {
                  return const _TypingIndicator();
                }
                // Offset index when loading indicator is prepended
                final msgIndex =
                    messages.length - 1 - (isLoading ? index - 1 : index);
                if (msgIndex < 0 || msgIndex >= messages.length) {
                  return const SizedBox.shrink();
                }
                final message = messages[msgIndex];
                return _MessageBubble(
                  message: message,
                  onSuggestionTap: _sendMessage,
                );
              },
            ),
          ),
          // Input row
          _buildInputRow(isLoading),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface0,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // Annapurna avatar
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                gradient: AppColors.neonGradient,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  '\u{1F64F}',
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Annapurna',
                  style: AppTypography.headingMd.copyWith(
                    fontSize: 17,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Your AI Nutrition Coach',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.textDisabled,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Online indicator
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.leaf500,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.history, color: AppColors.textSecondary),
                tooltip: 'Chat history',
                onPressed: () => Scaffold.of(ctx).openEndDrawer(),
              ),
            ),
          ],
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.surface300),
      ),
    );
  }

  Widget _buildInputRow(bool isLoading) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface100,
        border: Border(
          top: BorderSide(color: AppColors.surface300),
        ),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 12,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Text input
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 44, maxHeight: 120),
              decoration: BoxDecoration(
                color: AppColors.surface200,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.surface300),
              ),
              child: TextField(
                controller: _inputCtrl,
                focusNode: _focusNode,
                enabled: !isLoading,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Ask Annapurna anything...',
                  hintStyle: AppTypography.bodyMd.copyWith(
                    color: AppColors.textDisabled,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: InputBorder.none,
                ),
                onSubmitted: isLoading ? null : _sendMessage,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Send button
          GestureDetector(
            onTap: isLoading ? null : () => _sendMessage(_inputCtrl.text),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: isLoading ? null : AppColors.neonGradient,
                color: isLoading ? AppColors.surface300 : null,
                shape: BoxShape.circle,
                boxShadow: isLoading
                    ? null
                    : const [
                        BoxShadow(
                          color: Color(0x33F4880A),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: Icon(
                Icons.arrow_upward_rounded,
                color: isLoading ? AppColors.textDisabled : Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Message Bubble ────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final ValueChanged<String> onSuggestionTap;

  const _MessageBubble({
    required this.message,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Assistant avatar
              if (!isUser) ...[
                Container(
                  width: 28,
                  height: 28,
                  margin: const EdgeInsets.only(right: 8, bottom: 2),
                  decoration: const BoxDecoration(
                    gradient: AppColors.neonGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'A',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.surface100,
                      ),
                    ),
                  ),
                ),
              ],
              // Bubble
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: isUser
                      ? const BoxDecoration(
                          gradient: AppColors.neonGradient,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(18),
                            topRight: Radius.circular(4),
                            bottomLeft: Radius.circular(18),
                            bottomRight: Radius.circular(18),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x1AF4880A),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        )
                      : BoxDecoration(
                          color: AppColors.surface100,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(18),
                            bottomLeft: Radius.circular(18),
                            bottomRight: Radius.circular(18),
                          ),
                          border: Border.all(color: AppColors.surface300),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0A000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                  child: Text(
                    message.content,
                    style: AppTypography.bodyMd.copyWith(
                      color: isUser ? Colors.white : AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Timestamp
          Padding(
            padding: EdgeInsets.only(
              top: 4,
              left: isUser ? 0 : 36,
              right: 4,
            ),
            child: Text(
              DateFormat('h:mm a').format(message.createdAt),
              style: AppTypography.labelSm.copyWith(
                color: AppColors.textDisabled,
                fontSize: 10,
              ),
            ),
          ),
          // Quick suggestion chips (assistant only)
          if (!isUser && message.quickSuggestions.isNotEmpty) ...[
            const SizedBox(height: 8),
            _SuggestionChips(
              suggestions: message.quickSuggestions,
              onTap: onSuggestionTap,
            ),
          ],
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 250.ms, curve: Curves.easeOut)
        .slideY(begin: 0.06, end: 0, duration: 250.ms, curve: Curves.easeOut);
  }
}

// ── Quick Suggestion Chips ────────────────────────────────────────────────────

class _SuggestionChips extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onTap;

  const _SuggestionChips({
    required this.suggestions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        padding: const EdgeInsets.only(left: 36),
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap(suggestion);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface100,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.neon300, width: 1.5),
              ),
              child: Text(
                suggestion,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.neon600,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
              .animate(delay: (index * 60).ms)
              .fadeIn(duration: 200.ms)
              .slideX(begin: 0.15, end: 0, duration: 200.ms);
        },
      ),
    );
  }
}

// ── Typing Indicator (3 animated dots) ───────────────────────────────────────

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar
          Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(right: 8, bottom: 2),
            decoration: const BoxDecoration(
              gradient: AppColors.neonGradient,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'A',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.surface100,
                ),
              ),
            ),
          ),
          // Dots bubble
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: AppColors.surface300),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return Container(
                  width: 7,
                  height: 7,
                  margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
                  decoration: const BoxDecoration(
                    color: AppColors.neon400,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(
                      onPlay: (controller) => controller.repeat(),
                    )
                    .scaleXY(
                      begin: 0.6,
                      end: 1.0,
                      duration: 600.ms,
                      delay: (i * 200).ms,
                      curve: Curves.easeInOut,
                    )
                    .then()
                    .scaleXY(
                      begin: 1.0,
                      end: 0.6,
                      duration: 600.ms,
                      curve: Curves.easeInOut,
                    );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Conversation History Drawer ──────────────────────────────────────────────

class _ConversationHistoryDrawer extends ConsumerWidget {
  final Future<void> Function(String conversationId) onSelectConversation;
  final VoidCallback onNewChat;

  const _ConversationHistoryDrawer({
    required this.onSelectConversation,
    required this.onNewChat,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(conversationHistoryProvider);
    final activeId = ref.watch(conversationIdProvider);

    return Drawer(
      backgroundColor: AppColors.surface0,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  const Text('Chat History', style: AppTypography.headingMd),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add_comment_outlined, color: AppColors.neon500),
                    tooltip: 'New chat',
                    onPressed: onNewChat,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: historyAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Could not load history', style: AppTypography.bodyMd),
                  ),
                ),
                data: (conversations) {
                  if (conversations.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('\u{1F4AC}', style: TextStyle(fontSize: 40)),
                          const SizedBox(height: 8),
                          Text(
                            'No conversations yet',
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textDisabled),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: conversations.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 20, endIndent: 20),
                    itemBuilder: (_, i) {
                      final conv = conversations[i];
                      final isActive = conv.id == activeId;
                      return ListTile(
                        selected: isActive,
                        selectedTileColor: AppColors.neon500.withValues(alpha: 0.08),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        title: Text(
                          conv.title ?? 'Untitled',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: isActive ? AppColors.neon500 : AppColors.textPrimary,
                          ),
                        ),
                        subtitle: conv.lastMessage != null
                            ? Text(
                                conv.lastMessage!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodySm.copyWith(color: AppColors.textDisabled),
                              )
                            : null,
                        trailing: conv.lastMessageAt != null
                            ? Text(
                                _formatDate(conv.lastMessageAt!),
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.textDisabled,
                                  fontSize: 10,
                                ),
                              )
                            : null,
                        onTap: () => onSelectConversation(conv.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}';
  }
}
