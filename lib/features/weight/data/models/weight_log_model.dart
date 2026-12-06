import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nutrivision/features/weight/domain/entities/weight_log_entity.dart';

class WeightLogModel extends WeightLogEntity {
  const WeightLogModel({
    required super.id,
    required super.weightKg,
    required super.loggedAt,
    super.createdAt,
  });

  factory WeightLogModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? <String, dynamic>{};

    return WeightLogModel(
      id: document.id,
      weightKg: (data['weightKg'] as num?)?.toDouble() ?? 0,
      loggedAt: _parseDate(data['loggedAt']) ?? DateTime.now().toUtc(),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'weightKg': weightKg,
      'loggedAt': Timestamp.fromDate(loggedAt.toUtc()),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toUtc();
    }

    if (value is DateTime) {
      return value.toUtc();
    }

    if (value is String) {
      return DateTime.tryParse(value)?.toUtc();
    }

    return null;
  }
}