class WeightLogEntity {
  final String id;
  final double weightKg;
  final DateTime loggedAt;
  final DateTime? createdAt;

  const WeightLogEntity({
    required this.id,
    required this.weightKg,
    required this.loggedAt,
    this.createdAt,
  });
}