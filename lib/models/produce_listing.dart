class ProduceListing {
  final String crop;
  final String county;
  final double quantity;
  final String quantityUnit; // "bags" or "kg"
  final int priceKsh;
  final String priceUnit; // "bag" or "kg"
  final bool farmerVerified;
  final String icon;

  const ProduceListing({
    required this.crop,
    required this.county,
    required this.quantity,
    required this.quantityUnit,
    required this.priceKsh,
    required this.priceUnit,
    required this.farmerVerified,
    required this.icon,
  });

  static const List<ProduceListing> sample = [
    ProduceListing(
      crop: 'Maize',
      county: 'Kisii county',
      quantity: 500,
      quantityUnit: 'bags',
      priceKsh: 4200,
      priceUnit: 'bag',
      farmerVerified: true,
      icon: 'wheat',
    ),
    ProduceListing(
      crop: 'Vegetables',
      county: 'Kiambu county',
      quantity: 200,
      quantityUnit: 'kg',
      priceKsh: 120,
      priceUnit: 'kg',
      farmerVerified: true,
      icon: 'carrot',
    ),
  ];
}
