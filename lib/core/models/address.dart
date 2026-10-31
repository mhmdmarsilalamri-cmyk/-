import 'package:equatable/equatable.dart';

class GeoPoint extends Equatable {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  factory GeoPoint.fromJson(Map<String, dynamic> json) => GeoPoint(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  List<Object?> get props => [latitude, longitude];
}

class Address extends Equatable {
  const Address({
    required this.label,
    required this.addressLine,
    required this.city,
    required this.countryCode,
    this.coordinates,
  });

  final String label;
  final String addressLine;
  final String city;
  final String countryCode;
  final GeoPoint? coordinates;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    label: json['label'] as String,
    addressLine: json['addressLine'] as String,
    city: json['city'] as String,
    countryCode: json['countryCode'] as String,
    coordinates: json['coordinates'] == null
        ? null
        : GeoPoint.fromJson(
            Map<String, dynamic>.from(json['coordinates'] as Map),
          ),
  );

  Map<String, dynamic> toJson() => {
    'label': label,
    'addressLine': addressLine,
    'city': city,
    'countryCode': countryCode,
    'coordinates': coordinates?.toJson(),
  };

  @override
  List<Object?> get props => [
    label,
    addressLine,
    city,
    countryCode,
    coordinates,
  ];
}
