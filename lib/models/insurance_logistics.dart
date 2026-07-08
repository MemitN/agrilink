class InsurancePlan {
  final String name;
  final String provider;
  final String coverageType; // "Weather index", "Crop", "Livestock"
  final int premiumKshPerSeason;
  final int coverageKsh;
  final String description;

  const InsurancePlan({
    required this.name,
    required this.provider,
    required this.coverageType,
    required this.premiumKshPerSeason,
    required this.coverageKsh,
    required this.description,
  });
}

class LogisticsProvider {
  final String name;
  final String vehicleType; // "Pickup", "Lorry", "Motorbike"
  final double capacityTons;
  final int pricePerKmKsh;
  final bool isAvailableNow;

  const LogisticsProvider({
    required this.name,
    required this.vehicleType,
    required this.capacityTons,
    required this.pricePerKmKsh,
    required this.isAvailableNow,
  });
}
