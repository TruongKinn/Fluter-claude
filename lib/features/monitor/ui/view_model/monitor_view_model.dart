import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/ui/providers/auth_user_provider.dart';
import '../../model/monitor_target.dart';
import '../../repository/monitor_repository.dart';

const freeMonitorLimit = 3;

class MonitorItem {
  const MonitorItem(this.target, this.status);

  final MonitorTarget target;

  /// Null while the check is in progress.
  final MonitorStatus? status;
}

final monitorViewModelProvider =
    AsyncNotifierProvider<MonitorViewModel, List<MonitorItem>>(
        MonitorViewModel.new);

class MonitorViewModel extends AsyncNotifier<List<MonitorItem>> {
  final _repository = MonitorRepository();

  @override
  Future<List<MonitorItem>> build() async {
    ref.watch(authUserIdProvider);
    final targets = await _repository.load();
    Future.microtask(refresh);
    return [for (final t in targets) MonitorItem(t, null)];
  }

  Future<void> refresh() async {
    final items = state.value;
    if (items == null) return;
    await Future.wait(items.map((item) => _check(item.target)));
  }

  Future<void> add(MonitorType type, String address) async {
    final target = MonitorTarget(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      address: address,
    );
    state = AsyncData([...?state.value, MonitorItem(target, null)]);
    await _save();
    await _check(target);
  }

  Future<void> remove(String id) async {
    state = AsyncData([
      for (final item in state.value ?? <MonitorItem>[])
        if (item.target.id != id) item,
    ]);
    await _save();
  }

  Future<void> setToken(String token) async {
    await _repository.saveToken(token);
    await refresh();
  }

  Future<void> _save() => _repository
      .save([for (final item in state.value ?? <MonitorItem>[]) item.target]);

  Future<void> _check(MonitorTarget target) async {
    final status = await _repository.check(target);
    await _repository.saveStatus(target.id, status);
    if (!ref.mounted) return;
    // Items removed during the check stay removed.
    state = AsyncData([
      for (final item in state.value ?? <MonitorItem>[])
        item.target.id == target.id ? MonitorItem(target, status) : item,
    ]);
  }
}
