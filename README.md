# Foodie Pocket (food_app)

## นายณัฐจักษ์  กายชาติ 65114540185


แอปบันทึกเมนูอาหารแบบ Cross‑platform ที่พัฒนาด้วย Flutter เชื่อมต่อฐานข้อมูลผ่าน PocketBase เพื่อจัดการรายการอาหาร เพิ่ม/แก้ไข/ลบ และสุ่มเมนูแนะนำได้อย่างรวดเร็ว

## ฟีเจอร์หลัก
- รายการอาหาร: แสดงชื่อ ประเภท คำอธิบาย รูปภาพ และคะแนนเรตติ้ง
- จัดการรายการ: เพิ่ม แก้ไข ลบ รายการอาหารแบบเรียลไทม์ผ่าน PocketBase
- สุ่มเมนู: เลือกเมนูแบบสุ่มพร้อมแอนิเมชันสวยงาม
- รองรับหลายแพลตฟอร์ม: iOS / Android / Web / Desktop (Windows, macOS, Linux)

## เทคโนโลยีที่ใช้
- Flutter (Material 3), Dart SDK 3.8+
- PocketBase (Backend/DB แบบ lightweight)
- Packages: `pocketbase`, `faker`, `args`, `cupertino_icons`

## โครงสร้างไฟล์ที่เกี่ยวข้อง
- โค้ดหลัก: `lib/main.dart`
- หน้ารายการอาหาร: `lib/screens/food_list_page.dart`
- หน้าเพิ่ม/แก้ไข: `lib/screens/add_edit_food_page.dart`
- หน้าสุ่มเมนู: `lib/screens/random_food_page.dart`
- โมเดลข้อมูล: `lib/models/food_model.dart`
- ค่าคงที่/ตั้งค่าเซิร์ฟเวอร์: `lib/constants.dart`
- สคริปต์สร้างข้อมูลตัวอย่าง: `generate_mock_data.dart`

## ความต้องการระบบ
- Flutter SDK 3.24+ (Dart 3.8+)
- PocketBase server ที่รันอยู่ (ค่าเริ่มต้นชี้ไปที่ `http://127.0.0.1:8090`)

ตั้งค่า URL ของ PocketBase ได้ที่ไฟล์: `lib/constants.dart:2`
```dart
const String pocketbaseUrl = 'http://127.0.0.1:8090';
```

## เตรียม PocketBase อย่างย่อ
1) ดาวน์โหลด PocketBase จากเว็บไซต์ทางการ แล้วแตกไฟล์ไบนารี
2) สั่งรันเซิร์ฟเวอร์: `./pocketbase serve`
3) สร้างคอลเลกชัน `foods` และฟิลด์แนะนำ:
   - `name` (text)
   - `category` (text)
   - `description` (text)
   - `image_url` (text/URL)
   - `rating` (number, 0.0 – 5.0)

หมายเหตุ: ปรับสิทธิ์การเข้าถึง (list/view/create/update/delete) ตามการใช้งาน หรือทดสอบแบบเปิดสิทธิ์เฉพาะเครือข่ายท้องถิ่น

## วิธีรันแอป
```bash
flutter pub get
flutter run            # เลือกอุปกรณ์ปลายทาง หรือ
flutter run -d chrome  # รันเป็นเว็บ
```

## สร้างข้อมูลตัวอย่าง (Seeder)
สคริปต์ `generate_mock_data.dart` จะยิงข้อมูลสุ่มไปยังคอลเลกชัน `foods` ผ่าน PocketBase

ตัวอย่างการใช้งาน:
```bash
# ใส่จำนวนที่ต้องการด้วยออปชัน --count หรือ -c (ค่าเริ่มต้น 10)
dart run generate_mock_data.dart --count 20
```

ตรวจสอบให้แน่ใจว่า PocketBase เปิดอยู่และ `pocketbaseUrl` ชี้ถูกต้องก่อนรันสคริปต์

## การปรับแต่ง
- ปรับธีม/สีหลักได้ที่ `lib/main.dart`
- เปลี่ยนปลายทาง PocketBase ได้ที่ `lib/constants.dart`
- เพิ่มฟิลด์ข้อมูลเพิ่มเติมให้โมเดลได้ที่ `lib/models/food_model.dart` และอัปเดต UI ตามไฟล์หน้าต่างๆ

## ใบอนุญาต
โปรเจกต์เพื่อการศึกษา/สาธิตการทำงานของ Flutter + PocketBase ผู้ใช้สามารถปรับแก้ให้เหมาะกับงานของตนได้ตามต้องการ
