enum SyncStatus { pending, synced, failed }

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    required this.syncStatus,
    this.lastSyncAttempt,
    this.retryCount = 0,
  });

  final String id;
  final String shopName;
  final String outcome;
  final String note;
  final DateTime createdAt;
  final SyncStatus syncStatus;
  final DateTime? lastSyncAttempt;
  final int retryCount;

  Map<String, Object?> toMap() => {
        'id': id,
        'shopName': shopName,
        'outcome': outcome,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
        'syncStatus': syncStatus.name,
        'lastSyncAttempt': lastSyncAttempt?.toIso8601String(),
        'retryCount': retryCount,
      };

  factory Visit.fromMap(Map<String, Object?> map) => Visit(
        id: map['id']! as String,
        shopName: map['shopName']! as String,
        outcome: map['outcome']! as String,
        note: map['note'] as String? ?? '',
        createdAt: DateTime.parse(map['createdAt']! as String),
        syncStatus: SyncStatus.values.byName(map['syncStatus']! as String),
        lastSyncAttempt: map['lastSyncAttempt'] == null
            ? null
            : DateTime.parse(map['lastSyncAttempt']! as String),
        retryCount: map['retryCount'] as int? ?? 0,
      );

  Visit copyWith({
    SyncStatus? syncStatus,
    DateTime? lastSyncAttempt,
    int? retryCount,
  }) =>
      Visit(
        id: id,
        shopName: shopName,
        outcome: outcome,
        note: note,
        createdAt: createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
        lastSyncAttempt: lastSyncAttempt ?? this.lastSyncAttempt,
        retryCount: retryCount ?? this.retryCount,
      );
}
