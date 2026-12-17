import '../models/visit.dart';

abstract interface class VisitRepository {
  Future<void> insert(Visit visit);
  Future<List<Visit>> getToday();
  Future<List<Visit>> getNeedingSync();
  Future<void> update(Visit visit);
}
