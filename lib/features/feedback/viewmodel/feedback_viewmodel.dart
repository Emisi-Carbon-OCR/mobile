import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/feedback_repository.dart';

class FeedbackState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;

  FeedbackState({this.isLoading = false, this.isSuccess = false, this.error});

  FeedbackState copyWith({
  bool? isLoading,
  bool? isSuccess,
  String? error,
}) {
  return FeedbackState(
    isLoading: isLoading ?? this.isLoading,
    isSuccess: isSuccess ?? this.isSuccess,
    error: error,
  );
}
}

class FeedbackViewModel extends StateNotifier<FeedbackState> {
  final FeedbackRepository _repo;

  FeedbackViewModel(this._repo) : super(FeedbackState());

  // Parameter rating tetap ada untuk validasi UI, tapi tidak dikirim ke backend
  Future<void> submitReview(int rating, String comment) async {
  if (comment.trim().isEmpty) {
    state = state.copyWith(error: "Komentar tidak boleh kosong.");
    return;
  }

  state = state.copyWith(isLoading: true, error: null);

  try {
    final aiResult = await _repo.analyzeSentiment(comment);
    final String sentimentLabel = aiResult['label'];
    final double confidenceScore = aiResult['confidence'];

    await _repo.submitFeedback(
      comment: comment,
      sentiment: sentimentLabel,
      confidence: confidenceScore,
    );

    state = state.copyWith(isLoading: false, isSuccess: true);
  } catch (e) {
    state = state.copyWith(isLoading: false, error: e.toString());
  }
}

}

final feedbackRepoProvider = Provider((ref) => FeedbackRepository());
final feedbackViewModelProvider = StateNotifierProvider.autoDispose<FeedbackViewModel, FeedbackState>((ref) {
  return FeedbackViewModel(ref.read(feedbackRepoProvider));
});