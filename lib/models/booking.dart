import 'package:intl/intl.dart';

class Room {
  final String id;
  final String name;
  final String type;
  final String imageUrl;
  final int capacity;
  final int pricePerHour;
  final List<String> amenities;
  final bool isAvailable;

  Room({
    required this.id,
    required this.name,
    required this.type,
    required this.imageUrl,
    required this.capacity,
    required this.pricePerHour,
    required this.amenities,
    required this.isAvailable,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      imageUrl: json['imageUrl'],
      capacity: json['capacity'],
      pricePerHour: json['pricePerHour'],
      amenities: List<String>.from(json['amenities']),
      isAvailable: json['isAvailable'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'imageUrl': imageUrl,
      'capacity': capacity,
      'pricePerHour': pricePerHour,
      'amenities': amenities,
      'isAvailable': isAvailable,
    };
  }
}

class Booking {
  final String id;
  final Room room;
  final DateTime date;
  final String timeSlot;
  final int durationHours;
  final int totalPrice;
  final String status;

  Booking({
    required this.id,
    required this.room,
    required this.date,
    required this.timeSlot,
    required this.durationHours,
    required this.totalPrice,
    required this.status,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      room: Room.fromJson(json['room']),
      date: DateTime.parse(json['date']),
      timeSlot: json['timeSlot'],
      durationHours: json['durationHours'],
      totalPrice: json['totalPrice'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room': room.toJson(),
      'date': DateFormat('yyyy-MM-dd').format(date),
      'timeSlot': timeSlot,
      'durationHours': durationHours,
      'totalPrice': totalPrice,
      'status': status,
    };
  }
}
