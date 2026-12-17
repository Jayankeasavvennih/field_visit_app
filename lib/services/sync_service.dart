import 'dart:async';
import 'dart:math';

import '../models/visit.dart';
import '../repositories/visit_repository.dart';

typedef SyncOutcome = Future<bool> Function(Visit visit);

class SyncService {
  SyncService(this._repository,
      {SyncOutcome? outcome, Duration delay = const Duration(milliseconds: 500)})
      : _outcome = outcome ?? _randomOutcome,
        _delay = delay;

  final VisitRepository _repository;
  final SyncOutcome _outcome;
  final Duration _delay;
  final Set<String> _inFlight = {};

  static Future<bool> _randomOutcome(Visit visit) async => Random().nextDouble() >= 0.25;

  Future<bool> sync(Visit visit) async {
    if (!_inFlight.add(visit.id)) return false;
    try {
      await Future<void>.delayed(_delay);
      var succeeded = false;
      try {
        succeeded = await _outcome(visit);
      } catch (_) {
        // A transport exception is still a failed attempt; the record stays local.
      }
      await _repository.update(visit.copyWith(
        syncStatus: succeeded ? SyncStatus.synced : SyncStatus.failed,
        lastSyncAttempt: DateTime.now(),
        retryCount: visit.retryCount + 1,
      ));
      return succeeded;
    } finally {
      _inFlight.remove(visit.id);
    }
  }

  Future<void> syncAll() async {
    final visits = await _repository.getNeedingSync();
    await Future.wait(visits.map(sync));
  }
}
