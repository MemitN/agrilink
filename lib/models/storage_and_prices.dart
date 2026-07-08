class StorageFacility {
  final String name;
  final String county;
  final String type; // "Cold storage", "Hermetic silo", "Warehouse"
  final double distanceKm;
  final int pricePerBagPerMonthKsh;
  final bool hasAvailability;

  const StorageFacility({
    required this.name,
    required this.county,
    required this.type,
    required this.distanceKm,
    required this.pricePerBagPerMonthKsh,
    required this.hasAvailability,
  });
}

enum PriceTrend { rising, falling, stable }

class CropPricePoint {
  final String cropName;
  final int currentPriceKsh;
  final String unit; // "bag", "kg"
  final PriceTrend trend;
  final double changePercent;
  final List<double> last7Days;

  const CropPricePoint({
    required this.cropName,
    required this.currentPriceKsh,
    required this.unit,
    required this.trend,
    required this.changePercent,
    required this.last7Days,
  });
}
