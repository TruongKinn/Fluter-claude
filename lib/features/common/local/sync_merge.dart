typedef JsonList = List<Map<String, dynamic>>;

/// Decides which list to keep when the device and the server both have one.
///
/// [owner] is the account the local list was last synced with.
JsonList mergeLists({
  required JsonList local,
  required int localUpdated,
  required String? owner,
  required String userId,
  required JsonList? remote,
  required int remoteUpdated,
}) {
  if (owner != null && owner != userId) return remote ?? [];
  if (remote == null) return local;
  if (owner == null) {
    // First sign-in on this device: keep what was made as a guest.
    final ids = {for (final item in remote) item['id']};
    return [
      ...remote,
      for (final item in local)
        if (!ids.contains(item['id'])) item,
    ];
  }
  return localUpdated > remoteUpdated ? local : remote;
}
