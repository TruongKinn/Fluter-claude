import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/ui/providers/auth_user_provider.dart';
import '../../model/monitor_record.dart';
import '../../model/monitor_target.dart';
import '../../repository/monitor_repository.dart';

const freeMonitorLimit = 3;

class MonitorItem {
  const MonitorItem(this.target, this.status,
      [this.record = const MonitorRecord()]);

  final MonitorTarget target;

  /// Null until the first check of this session has answered.
  final MonitorStatus? status;
  final MonitorRecord record;
}

final monitorViewModelProvider =
    AsyncNotifierProvider<MonitorViewModel, List<MonitorItem>>(
        MonitorViewModel.new);

class MonitorViewModel extends AsyncNotifier<List<MonitorItem>> {
  final _repository = MonitorRepository();

  @override
  Future<List<MonitorItem>> build() async {
    ref.watch(authUserIdProvider);
    await _repository.reload();
    final items = [
      for (final t in await _repository.load())
        MonitorItem(t, null, await _repository.loadRecord(t.id)),
    ];
    Future.microtask(refresh);
    return items;
  }

  Future<void> refresh() async {
    final items = state.value;
    if (items == null) return;
    await _repository.reload();
    await Future.wait(items.map((item) => _check(item.target)));
  }

  Future<void> check(String id) async {
    for (final item in state.value ?? <MonitorItem>[]) {
      if (item.target.id == id) await _check(item.target);
    }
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
    await _repository.removeRecord(id);
  }

  Future<void> setToken(String token) async {
    await _repository.saveToken(token);
    await refresh();
  }

  Future<void> _save() => _repository
      .save([for (final item in state.value ?? <MonitorItem>[]) item.target]);

  Future<void> _check(MonitorTarget target) async {
    final check = await _repository.check(target);
    final record = await _repository.record(target.id, check);
    if (!ref.mounted) return;
    // Items removed during the check stay removed.
    state = AsyncData([
      for (final item in state.value ?? <MonitorItem>[])
        item.target.id == target.id
            ? MonitorItem(target, check.status, record)
            : item,
    ]);
  }
}
