class Service {
  final String id;
  final String name;
  final int duration;
  final int price;

  Service({
    required this.id,
    required this.name,
    required this.duration,
    required this.price,
  });

  // Needed for contains(), remove(), comparison
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Service &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}
