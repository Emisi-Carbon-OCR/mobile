import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile_repository.dart';

class ProfileState {
  final bool isLoading;
  final Map<String, dynamic>? user;
  final String? error;

  ProfileState({this.isLoading = false, this.user, this.error});
}

class ProfileViewModel extends StateNotifier<ProfileState> {
  final ProfileRepository _repo;

  ProfileViewModel(this._repo) : super(ProfileState());

  Future<void> loadProfile() async {
    state = ProfileState(isLoading: true);
    try {
      final data = await _repo.getProfile();
      state = ProfileState(isLoading: false, user: data);
    } catch (e) {
      state = ProfileState(isLoading: false, error: e.toString());
    }
  }
}

// Provider
final profileRepositoryProvider = Provider((ref) => ProfileRepository());
final profileViewModelProvider = StateNotifierProvider<ProfileViewModel, ProfileState>((ref) {
  return ProfileViewModel(ref.read(profileRepositoryProvider));
});