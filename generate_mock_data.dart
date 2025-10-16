// ไฟล์: generate_mock_data.dart
import 'dart:io';
import 'package:args/args.dart';
import 'package:faker/faker.dart';
import 'package:pocketbase/pocketbase.dart';

// เราต้อง import ไฟล์ constants.dart เพื่อใช้ pocketbaseUrl
import 'lib/constants.dart';

Future<void> main(List<String> arguments) async {
  // ตั้งค่าการรับ argument จาก command line
  final parser = ArgParser()
    ..addOption('count', abbr: 'c', defaultsTo: '10', help: 'จำนวนข้อมูลที่ต้องการสร้าง');
  final argResults = parser.parse(arguments);

  // ดึงค่า count และแปลงเป็นตัวเลข
  final count = int.tryParse(argResults['count']) ?? 10;

  print('กำลังจะสร้างข้อมูลตัวอย่างจำนวน $count รายการ...');

  final pb = PocketBase(pocketbaseUrl);
  final faker = Faker();

  try {
    for (int i = 0; i < count; i++) {
      final foodData = {
        "name": faker.food.dish(),
        "category": faker.food.cuisine(),
        "description": faker.lorem.sentence(),
        // --- FIX: แก้ไขการสร้าง String ของ URL ---
        "image_url": 'https://picsum.photos/seed/${faker.randomGenerator.string(10)}/300/200',
        "rating": (faker.randomGenerator.decimal(scale: 1, min: 3.0) * 10).floor() / 10,
      };
      await pb.collection('foods').create(body: foodData);
      // แสดง progress
      stdout.write('\rสร้างรายการที่ ${i + 1}/$count');
    }
    print('\n\n✅ สร้างข้อมูลจำนวน $count รายการสำเร็จ!');
  } catch (e) {
    print('\n\n❌ เกิดข้อผิดพลาด: $e');
    print('โปรดตรวจสอบว่า PocketBase server กำลังทำงาน และ URL ใน `lib/constants.dart` ถูกต้อง');
  }
}
