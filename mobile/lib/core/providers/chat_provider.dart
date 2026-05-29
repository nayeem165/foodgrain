import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/chat_message_model.dart';
import '../services/api_service.dart';

final chatMessagesProvider =
    StateNotifierProvider<ChatNotifier, List<ChatMessageModel>>((ref) {
  return ChatNotifier();
});

class ChatNotifier extends StateNotifier<List<ChatMessageModel>> {
  ChatNotifier() : super([]) {
    _addWelcome();
  }

  void _addWelcome() {
    state = [
      ChatMessageModel(
        id: const Uuid().v4(),
        content:
            'Hello! I am GrainVision AI Assistant. Ask me about grain storage, farming, crop diseases, or market tips.',
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      ),
    ];
  }

  Future<void> sendMessage(String text, {String language = 'en'}) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessageModel(
      id: const Uuid().v4(),
      content: text.trim(),
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );
    state = [...state, userMsg];

    String reply;
    try {
      if (await ApiService.instance.isConnected()) {
        reply = await ApiService.instance.chatCompletion(text, language: language);
      } else {
        reply = _offlineReply(text);
      }
    } catch (_) {
      reply = _offlineReply(text);
    }

    state = [
      ...state,
      ChatMessageModel(
        id: const Uuid().v4(),
        content: reply,
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      ),
    ];
  }

  String _offlineReply(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('storage') || lower.contains('store')) {
      return 'Store grains at 12-14% moisture in airtight containers. '
          'Keep away from ground contact and inspect monthly for pests.';
    }
    if (lower.contains('rice')) {
      return 'Rice (Oryza sativa) should be dried to 14% moisture. '
          'Use hermetic bags in humid climates to prevent weevils.';
    }
    if (lower.contains('wheat')) {
      return 'Wheat needs aeration in bins. Keep moisture below 13% '
          'and monitor for rust and smut during storage.';
    }
    if (lower.contains('disease') || lower.contains('fungus')) {
      return 'Common grain diseases include Fusarium, aflatoxin, and smut. '
          'Discard moldy batches, improve ventilation, and consider fungicide treatment.';
    }
    if (lower.contains('moisture')) {
      return 'Use a moisture meter. Target 12-14% for cereals and below 12% for pulses.';
    }
    return 'I can help with grain storage, disease prevention, farming tips, and crop guidance. '
        'Try asking about a specific grain or storage method.';
  }

  void clear() => _addWelcome();
}
