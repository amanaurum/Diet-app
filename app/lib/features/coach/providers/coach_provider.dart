import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../../core/utils/env.dart';

// ── ChatMessage model ─────────────────────────────────────────────────────────

class ChatMessage {
  final String id;
  final String role; // 'user' or 'assistant'
  final String content;
  final List<String> quickSuggestions; // non-empty only for assistant messages
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.quickSuggestions = const [],
    required this.createdAt,
  });

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}

// ── Active conversation ID ────────────────────────────────────────────────────

final conversationIdProvider = StateProvider<String?>((ref) => null);

// ── Loading state ─────────────────────────────────────────────────────────────

final coachLoadingProvider = StateProvider<bool>((ref) => false);

// ── Messages notifier ─────────────────────────────────────────────────────────

class MessagesNotifier extends StateNotifier<List<ChatMessage>> {
  MessagesNotifier() : super([_welcomeMessage]);

  static const List<String> _defaultSuggestions = [
    'What should I eat for breakfast?',
    'I had biryani for lunch \u{1F605} help me balance dinner',
    'Am I hitting my protein target?',
    'Suggest a post-workout meal',
    "I'm fasting today, what can I eat?",
    'Show me my nutrition this week',
  ];

  static final ChatMessage _welcomeMessage = ChatMessage(
    id: 'welcome',
    role: 'assistant',
    content:
        'Namaste! \u{1F64F} I\'m Annapurna, your personal Indian nutrition coach. '
        'I know your diet preferences, health goals, and can help you make the best '
        'food choices. What would you like to know today?',
    quickSuggestions: _defaultSuggestions,
    createdAt: DateTime.now(),
  );

  void addUserMessage(String content) {
    state = [
      ...state,
      ChatMessage(
        id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
        role: 'user',
        content: content,
        createdAt: DateTime.now(),
      ),
    ];
  }

  void addAssistantMessage({
    required String content,
    List<String> quickSuggestions = const [],
  }) {
    state = [
      ...state,
      ChatMessage(
        id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
        role: 'assistant',
        content: content,
        quickSuggestions: quickSuggestions,
        createdAt: DateTime.now(),
      ),
    ];
  }

  void clear() {
    state = [_welcomeMessage];
  }
}

final messagesProvider =
    StateNotifierProvider<MessagesNotifier, List<ChatMessage>>(
  (ref) => MessagesNotifier(),
);

// ── Coach API service ─────────────────────────────────────────────────────────

class CoachService {
  final Dio _dio;

  CoachService(this._dio);

  Future<CoachReply> sendMessage({
    required String message,
    String? conversationId,
  }) async {
    final response = await _dio.post(
      '${Env.backendUrl}/coach/chat',
      data: {
        'message': message,
        if (conversationId != null) 'conversation_id': conversationId,
      },
      options: Options(
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    final data = response.data as Map<String, dynamic>;
    return CoachReply(
      conversationId: data['conversation_id'] as String?,
      reply: data['reply'] as String? ?? '',
      quickSuggestions: (data['quick_suggestions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      action: data['action'] as String?,
    );
  }
}

class CoachReply {
  final String? conversationId;
  final String reply;
  final List<String> quickSuggestions;
  final String? action;

  const CoachReply({
    this.conversationId,
    required this.reply,
    this.quickSuggestions = const [],
    this.action,
  });
}

// ── Conversation history providers ────────────────────────────────────────────

class ConversationPreview {
  final String id;
  final String? title;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime createdAt;

  const ConversationPreview({
    required this.id,
    this.title,
    this.lastMessage,
    this.lastMessageAt,
    required this.createdAt,
  });

  factory ConversationPreview.fromJson(Map<String, dynamic> json) {
    return ConversationPreview(
      id: json['id'] as String,
      title: json['title'] as String?,
      lastMessage: json['last_message'] as String?,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.tryParse(json['last_message_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

final conversationHistoryProvider =
    FutureProvider.autoDispose<List<ConversationPreview>>((ref) async {
  final dio = ref.read(_dioProvider);
  final response = await dio.get('${Env.backendUrl}/coach/conversations');
  final data = response.data as List<dynamic>;
  return data
      .map((e) => ConversationPreview.fromJson(e as Map<String, dynamic>))
      .toList();
});

final _dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );
});

final coachServiceProvider = Provider<CoachService>((ref) {
  return CoachService(ref.read(_dioProvider));
});

/// Public accessor for the raw Dio instance (e.g. to fetch conversation messages).
final coachDioProvider = Provider<Dio>((ref) => ref.read(_dioProvider));
