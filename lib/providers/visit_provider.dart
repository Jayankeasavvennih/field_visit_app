import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/visit.dart';
import '../repositories/visit_repository.dart';
import '../services/sync_service.dart';

class VisitProvider extends ChangeNotifier {
  VisitProvider(this._repository, this._syncService);
  final VisitRepository _repository;
  final SyncService _syncService;
  final _uuid = const Uuid();

  List<Visit> visits = [];
  bool isLoading = true;
  bool isSaving = false;
  bool isSyncing = false;
  String? error;

  Future<void> initialize() async {
    await refresh();
    await retrySync();
  }

  Future<void> refresh() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      visits = await _repository.getToday();
    } catch (_) {
      error = 'Could not load visits. Please try again.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addVisit({required String shopName, required String outcome, required String note}) async {
    isSaving = true;
    notifyListeners();
    try {
      final visit = Visit(
        id: _uuid.v4(), shopName: shopName.trim(), outcome: outcome,
        note: note.trim(), createdAt: DateTime.now(), syncStatus: SyncStatus.pending,
      );
      await _repository.insert(visit);
      await refresh();
      await _syncService.sync(visit);
      await refresh();
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> retrySync() async {
    if (isSyncing) return;
    isSyncing = true;
    notifyListeners();
    try {
      await _syncService.syncAll();
      await refresh();
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }
}
