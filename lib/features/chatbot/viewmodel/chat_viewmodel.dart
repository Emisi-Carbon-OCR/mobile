import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/chat_repository.dart';
import '../model/chat_message.dart';

// State untuk menyimpan List Pesan dan Status Loading
class ChatState {
  final List<ChatMessage> question;
  final bool isLoading;

  ChatState({required this.question, this.isLoading = false});

  ChatState copyWith({List<ChatMessage>? messages, bool? isLoading}) {
    return ChatState(
      question: messages ?? this.question,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ChatViewModel extends StateNotifier<ChatState> {
  final ChatRepository _repository;

  ChatViewModel(this._repository) : super(ChatState(question: []));

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // 1. Tambahkan pesan User ke layar
    final userMsg = ChatMessage(text: text, isUser: true, timestamp: DateTime.now());
    state = state.copyWith(
      messages: [...state.question, userMsg],
      isLoading: true, // Mulai loading
    );

    try {
      // 2. Kirim ke API
      final answer = await _repository.sendMessage(text);

      // 3. Tambahkan balasan Bot ke layar
      final botMsg = ChatMessage(text: answer, isUser: false, timestamp: DateTime.now());
      state = state.copyWith(
        messages: [...state.question, botMsg],
        isLoading: false,
      );
    } catch (e) {
      // Jika error, bot menjawab error
      final errorMsg = ChatMessage(text: "Error: $e", isUser: false, timestamp: DateTime.now());
      state = state.copyWith(
        messages: [...state.question, errorMsg],
        isLoading: false,
      );
    }
  }
}

// Provider
final chatRepositoryProvider = Provider((ref) => ChatRepository());
final chatViewModelProvider = StateNotifierProvider<ChatViewModel, ChatState>((ref) {
  return ChatViewModel(ref.read(chatRepositoryProvider));
});