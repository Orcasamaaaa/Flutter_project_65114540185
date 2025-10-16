import 'package:pocketbase/pocketbase.dart';

class Food {
  final String? id;
  final String name;
  final String category;
  final String description;
  final String imageUrl;
  final double rating;

  Food({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.rating,
  });

  factory Food.fromRecord(RecordModel record) {
    return Food(
      id: record.id,
      name: record.data['name'] ?? 'ไม่มีชื่อ',
      category: record.data['category'] ?? 'ไม่มีประเภท',
      description: record.data['description'] ?? 'ไม่มีคำอธิบาย',
      imageUrl: record.data['image_url'] ?? '',
      rating: (record.data['rating'] ?? 0.0).toDouble(),
    );
  }
}