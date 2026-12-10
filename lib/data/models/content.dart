class Posyandu {
  const Posyandu({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.carMin,
    required this.bikeMin,
    required this.walkMin,
    required this.rating,
    required this.openDays,
    required this.hours,
    required this.agenda,
    this.image,
  });
  final String id, name, address, openDays, hours;
  final String? image;
  final double distanceKm, rating;
  final int carMin, bikeMin, walkMin;
  final List<String> agenda;
}

class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.days,
    required this.hours,
    required this.experienceYears,
    required this.rating,
    required this.profile,
    this.image,
  });
  final String id, name, specialty, hospital, days, hours, profile;
  final String? image;
  final int experienceYears;
  final double rating;
}

class Article {
  const Article({
    required this.id,
    required this.title,
    required this.author,
    required this.date,
    required this.body,
    this.image,
  });
  final String id, title, author, date;
  final String? image;
  final List<String> body;
}

class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    required this.source,
    required this.date,
    required this.likes,
    required this.comments,
    required this.image,
  });
  final String id, title, source, date, image;
  final int likes, comments;
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.summary,
    required this.minutes,
    required this.minAgeMonths,
    required this.ingredients,
    required this.steps,
    this.image,
    this.stepImages = const [],
  });
  final String id, title, summary;
  final String? image;

  /// Foto per langkah, urut sesuai [steps]; boleh kosong.
  final List<List<String>> stepImages;
  final int minutes, minAgeMonths;
  final List<String> ingredients, steps;
}

enum ProductCategory {
  mpasi('MPASI'),
  hamil('Kebutuhan Hamil'),
  menyusui('Menyusui');

  const ProductCategory(this.label);
  final String label;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.strikePrice,
    required this.description,
    required this.weightGram,
    required this.originCity,
    required this.sold,
    this.image,
  });
  final String id, name, description, originCity;
  final String? image;
  final ProductCategory category;
  final int price, strikePrice, weightGram, sold;
}

enum OrderStatus {
  menungguBayar('Menunggu bayar'),
  dikemas('Dikemas'),
  dikirim('Dikirim'),
  diterima('Diterima');

  const OrderStatus(this.label);
  final String label;
}

class Order {
  const Order({
    required this.id,
    required this.date,
    required this.address,
    required this.items,
    required this.shipping,
    required this.status,
  });
  final String id, address;
  final DateTime date;
  final Map<String, int> items; // productId -> qty
  final int shipping;
  final OrderStatus status;

  Order withStatus(OrderStatus status) => Order(
    id: id,
    date: date,
    address: address,
    items: items,
    shipping: shipping,
    status: status,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'address': address,
    'items': items,
    'shipping': shipping,
    'status': status.name,
  };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    address: j['address'] as String,
    items: Map<String, int>.from(j['items'] as Map),
    shipping: j['shipping'] as int,
    status: OrderStatus.values.byName(j['status'] as String),
  );
}

enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage(this.role, this.text, this.time);
  final ChatRole role;
  final String text;
  final DateTime time;
}
