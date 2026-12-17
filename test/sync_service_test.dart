import 'package:flutter_test/flutter_test.dart';
import 'package:field_visit_app/models/visit.dart';
import 'package:field_visit_app/repositories/visit_repository.dart';
import 'package:field_visit_app/services/sync_service.dart';

class MemoryRepository implements VisitRepository {
  final Map<String, Visit> records = {};
  @override
  Future<void> insert(Visit visit) async => records[visit.id] = visit;
  @override
  Future<List<Visit>> getToday() async => records.values.toList();
  @override
  Future<List<Visit>> getNeedingSync() async => records.values.where((v) => v.syncStatus != SyncStatus.synced).toList();
  @override
  Future<void> update(Visit visit) async => records[visit.id] = visit;
}

Visit sample() => Visit(id: 'visit-1', shopName: 'Corner Shop', outcome: 'Interested', note: '', createdAt: DateTime(2026), syncStatus: SyncStatus.pending);

void main() {
  test('marks a visit synced after API success', () async {
    final repository = MemoryRepository()..records['visit-1'] = sample();
    final service = SyncService(repository, outcome: (_) async => true, delay: Duration.zero);
    expect(await service.sync(sample()), isTrue);
    expect(repository.records['visit-1']!.syncStatus, SyncStatus.synced);
    expect(repository.records['visit-1']!.retryCount, 1);
  });

  test('keeps a failed visit and retries it to synced', () async {
    final repository = MemoryRepository()..records['visit-1'] = sample();
    var attempts = 0;
    final service = SyncService(repository, outcome: (_) async => ++attempts > 1, delay: Duration.zero);
    expect(await service.sync(sample()), isFalse);
    expect(repository.records, contains('visit-1'));
    expect(repository.records['visit-1']!.syncStatus, SyncStatus.failed);
    await service.syncAll();
    expect(repository.records['visit-1']!.syncStatus, SyncStatus.synced);
    expect(repository.records['visit-1']!.retryCount, 2);
  });
}
