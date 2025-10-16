import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import '../models/food_model.dart';
import '../constants.dart';

class AddEditFoodPage extends StatefulWidget {
  final Food? food;
  const AddEditFoodPage({super.key, this.food});

  @override
  State<AddEditFoodPage> createState() => _AddEditFoodPageState();
}

class _AddEditFoodPageState extends State<AddEditFoodPage> {
  final _formKey = GlobalKey<FormState>();
  late final PocketBase pb;

  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _descriptionController;
  late TextEditingController _imageUrlController;
  late TextEditingController _ratingController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    pb = PocketBase(pocketbaseUrl);
    _nameController = TextEditingController(text: widget.food?.name);
    _categoryController = TextEditingController(text: widget.food?.category);
    _descriptionController = TextEditingController(text: widget.food?.description);
    _imageUrlController = TextEditingController(text: widget.food?.imageUrl);
    _ratingController = TextEditingController(text: widget.food?.rating.toString() ?? '0.0');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  Future<void> _saveFood() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      final foodData = {
        'name': _nameController.text, 'category': _categoryController.text, 'description': _descriptionController.text,
        'image_url': _imageUrlController.text, 'rating': double.tryParse(_ratingController.text) ?? 0.0,
      };

      try {
        if (widget.food == null) {
          await pb.collection('foods').create(body: foodData);
        } else {
          await pb.collection('foods').update(widget.food!.id!, body: foodData);
        }
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('บันทึกข้อมูลสำเร็จ!'), backgroundColor: Colors.green));
           Navigator.of(context).pop(true);
        }
      } catch (e) {
        if(mounted){ ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาดในการบันทึก: $e'), backgroundColor: Colors.red)); }
      } finally {
        if(mounted){ setState(() => _isSaving = false); }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.food == null ? 'เพิ่มรายการอาหาร' : 'แก้ไขรายการอาหาร')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _buildTextFormField(controller: _nameController, labelText: 'ชื่ออาหาร', icon: Icons.fastfood),
              const SizedBox(height: 16),
              _buildTextFormField(controller: _categoryController, labelText: 'ประเภทอาหาร', icon: Icons.category),
              const SizedBox(height: 16),
              _buildTextFormField(controller: _descriptionController, labelText: 'คำอธิบาย', icon: Icons.description, maxLines: 3),
              const SizedBox(height: 16),
              _buildTextFormField(controller: _imageUrlController, labelText: 'URL รูปภาพ', icon: Icons.image, validator: (value) {
                  if (value == null || value.isEmpty) { return 'กรุณาใส่ URL รูปภาพ'; }
                  // --- FIX: แก้ไขตรรกะการตรวจสอบ URL ---
                  if (Uri.tryParse(value)?.isAbsolute != true) { return 'รูปแบบ URL ไม่ถูกต้อง'; }
                  return null;
                }),
              const SizedBox(height: 16),
              _buildTextFormField(controller: _ratingController, labelText: 'คะแนน (0.0 - 5.0)', icon: Icons.star, keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: (value) {
                  if (value == null || value.isEmpty) { return 'กรุณาใส่คะแนน'; }
                  final rating = double.tryParse(value);
                  if (rating == null || rating < 0 || rating > 5) { return 'กรุณาใส่คะแนนระหว่าง 0.0 - 5.0'; }
                  return null;
                }),
              const SizedBox(height: 24),
              _isSaving ? const Center(child: CircularProgressIndicator()) : ElevatedButton.icon(onPressed: _saveFood, icon: const Icon(Icons.save), label: const Text('บันทึก'), style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), textStyle: const TextStyle(fontSize: 16))),
            ])),
      ),
    );
  }

  Widget _buildTextFormField({ required TextEditingController controller, required String labelText, required IconData icon, int? maxLines = 1, TextInputType? keyboardType, String? Function(String?)? validator, }) {
    return TextFormField(
      controller: controller, maxLines: maxLines, keyboardType: keyboardType,
      decoration: InputDecoration(labelText: labelText, prefixIcon: Icon(icon), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white),
      validator: validator ?? (value) { if (value == null || value.isEmpty) { return 'กรุณากรอก$labelText'; } return null; },
    );
  }
}
