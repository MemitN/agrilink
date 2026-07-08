enum NutrientLevel { low, adequate, high }

class SoilNutrient {
  final String name; // "Nitrogen (N)", "Phosphorus (P)", "Potassium (K)"
  final NutrientLevel level;
  final String value; // e.g. "12 mg/kg"

  const SoilNutrient({required this.name, required this.level, required this.value});
}

class SoilTestResult {
  final String plotName;
  final DateTime testDate;
  final double ph;
  final List<SoilNutrient> nutrients;
  final List<String> recommendations;
  final List<String> recommendedFertilizers;

  const SoilTestResult({
    required this.plotName,
    required this.testDate,
    required this.ph,
    required this.nutrients,
    required this.recommendations,
    required this.recommendedFertilizers,
  });

  String get phLabel {
    if (ph < 5.5) return 'Acidic';
    if (ph > 7.5) return 'Alkaline';
    return 'Neutral';
  }
}
