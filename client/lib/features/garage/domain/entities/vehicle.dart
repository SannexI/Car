
class Vehicle {
  final String id;
  final String model;
  final String vin;
  final int year;
  final String brand;
  final int currentOdometer;
  final String? photoUrl;


  const Vehicle ({
    required this.id,
    required this.model,
    required this.vin,
    required this.brand,
    required this.year,
    required this.currentOdometer,
    required this.photoUrl,
    
  });
}