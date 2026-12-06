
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
    final data = document.data();

    if (data == null) {
      throw const FormatException(
        'Weight log document does not exist.',
      );
    }

    final rawWeight = data['weightKg'];

    if (rawWeight is! num) {
      throw const FormatException(
        'Invalid weight value.',
      );
    }

    final weightKg = rawWeight.toDouble();

    if (!weightKg.isFinite || weightKg <= 0) {
      throw const FormatException(
        'Invalid weight value.',
      );
    }

    final loggedAt = _parseDate(data['loggedAt']);

    if (loggedAt == null) {
      throw const FormatException(
        'Invalid weight log date.',
      );
    }

    return WeightLogModel(
      id: document.id,
      weightKg: weightKg,
      loggedAt: loggedAt,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'weightKg': weightKg,
      'loggedAt': Timestamp.fromDate(
        loggedAt.toUtc(),
      ),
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
