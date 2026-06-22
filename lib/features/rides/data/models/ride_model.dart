class RideModel {
  final String id;
  final String riderId;
  final String? driverId;
  final String driverName;
  final String pickupAddress;
  final String destinationAddress;
  final double pickupLat;
  final double pickupLng;
  final double destinationLat;
  final double destinationLng;
  final String status;
  final double distance;
  final double price;
  final DateTime? createdAt;
  final DateTime? completedAt;

  RideModel({
    required this.id,
    required this.riderId,
    this.driverId,
    this.driverName = '',
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.destinationLat,
    required this.destinationLng,
    this.status = 'searching',
    this.distance = 0,
    this.price = 0,
    this.createdAt,
    this.completedAt,
  });

  factory RideModel.fromJson(Map<String, dynamic> json) {
    return RideModel(
      id: json['id'],
      riderId: json['rider_id'],
      driverId: json['driver_id'],
      driverName: (json['driver'] as Map<String, dynamic>?)?['name']
              as String? ??
          '',
      pickupAddress: json['pickup_address'],
      destinationAddress: json['destination_address'],
      pickupLat: (json['pickup_lat'] as num).toDouble(),
      pickupLng: (json['pickup_lng'] as num).toDouble(),
      destinationLat: (json['destination_lat'] as num).toDouble(),
      destinationLng: (json['destination_lng'] as num).toDouble(),
      status: json['status'],
      distance: (json['distance'] ?? 0 as num).toDouble(),
      price: (json['price'] ?? 0 as num).toDouble(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rider_id': riderId,
      'driver_id': driverId,
      'pickup_address': pickupAddress,
      'destination_address': destinationAddress,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'destination_lat': destinationLat,
      'destination_lng': destinationLng,
      'status': status,
      'distance': distance,
      'price': price,
    };
  }
}
