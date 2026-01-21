import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/dashboard_model.dart';
import '../data/dashboard_repository.dart';

abstract class DashboardState {}
class DashboardInitial extends DashboardState {}
class DashboardLoading extends DashboardState {}
class DashboardSuccess extends DashboardState { final DashboardData data; DashboardSuccess(this.data); }
class DashboardError extends DashboardState { final String message; DashboardError(this.message); }

class DashboardViewModel extends StateNotifier<DashboardState> {
  final DashboardRepository _repo;
  DashboardViewModel(this._repo) : super(DashboardInitial());

  Future<void> loadDashboard() async {
    state = DashboardLoading();
    try {
      final data = await _repo.getDashboardData();
      state = DashboardSuccess(data);
    } catch (e) {
      state = DashboardError(e.toString());
    }
  }
}

final dashboardRepoProvider = Provider((ref) => DashboardRepository());
final dashboardViewModelProvider = StateNotifierProvider<DashboardViewModel, DashboardState>((ref) => DashboardViewModel(ref.read(dashboardRepoProvider)));