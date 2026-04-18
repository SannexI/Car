import '../../domain/entities/vehicle.dart';

class VehicleModel extends Vehicle {
  const VehicleModel ({
    required super.id, 
    required super.brand,
    required super.currentOdometer,
    required super.model,
    super.photoUrl,
    required super.vin,
    required super.year,
  });

  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      id: map['id'] as String, 
      brand: map['brand'] as String, 
      currentOdometer: map['currentOdometer'] as int, 
      model: map['model'] as String, 
      vin: map['vin'] as String, 
      year: map['year'] as int,
      photoUrl: map['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id":id, 
      'brand': brand,
      'model': model,
      'year': year,
      'vin': vin,
      'currentOdometer': currentOdometer,
      'photoUrl': photoUrl,
    };
  }
}