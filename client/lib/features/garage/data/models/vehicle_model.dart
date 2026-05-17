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
    required super.photoKey,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as String, 
      brand: json['brand'] as String, 
      currentOdometer: json['currentOdometer'] as int, 
      model: json['model'] as String, 
      vin: json['vin'] as String? ?? '', 
      year: json['year'] as int? ?? 0,
      photoUrl: json['photoUrl'] as String?,
      photoKey: json['photoKey'] as String? ?? 'ford_focus_silver',
    );
  }

  factory VehicleModel.fromMap(Map <String, dynamic> map) {
    return VehicleModel.fromJson(map);
  }

  Map<String, dynamic> toJson() {
    return {
      "id":id, 
      'brand': brand,
      'model': model,
      'year': year,
      'vin': vin,
      'currentOdometer': currentOdometer,
      'photoUrl': photoUrl,
      'photoKey': photoKey,
    };
  }

  Map<String, dynamic> toMap() {
    return toJson();
  }
}