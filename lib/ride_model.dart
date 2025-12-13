class Ride {
  final int? id;
  final String name;
  final String route;
  final String time;
  final String price;
  final String phone;
  final String category; // New Field

  Ride({
    this.id,
    required this.name,
    required this.route,
    required this.time,
    required this.price,
    required this.phone,
    this.category = "Economy", // Default
  });

  factory Ride.fromJson(Map<String, dynamic> json) {
    return Ride(
      id: json['id'],
      name: json['name'],
      route: json['route'],
      time: json['time'],
      price: json['price'].toString(),
      phone: json['phone'] ?? '',
      category: json['category'] ?? 'Economy',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'route': route,
      'time': time,
      'price': price,
      'phone': phone,
      'category': category,
    };
  }
}