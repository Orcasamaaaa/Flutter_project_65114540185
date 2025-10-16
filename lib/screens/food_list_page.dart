import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';

import '../constants.dart';
import '../models/food_model.dart';
import 'add_edit_food_page.dart';
import 'random_food_page.dart';

const double _maxContentWidth = 900;
const LinearGradient _pageGradient = LinearGradient(
  colors: [Color(0xFFFFF3DA), Color(0xFFFFB347)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

class FoodListPage extends StatefulWidget {
  const FoodListPage({super.key});

  @override
  State<FoodListPage> createState() => _FoodListPageState();
}

class _FoodListPageState extends State<FoodListPage> {
  late final PocketBase pb;
  List<Food> _foods = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    pb = PocketBase(pocketbaseUrl);
    _fetchFoods();
  }

  Future<void> _fetchFoods() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final records = await pb
          .collection('foods')
          .getFullList(sort: '-created');
      setState(() {
        _foods = records.map(Food.fromRecord).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error =
            'เกิดข้อผิดพลาดในการโหลดข้อมูล: $e\nโปรดตรวจสอบการตั้งค่า PocketBase';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteFood(String foodId) async {
    try {
      await pb.collection('foods').delete(foodId);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('ลบรายการอาหารสำเร็จ')));
      }
      _fetchFoods();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('ไม่สามารถลบรายการได้: $e')));
      }
    }
  }

  void _navigateToAddEditPage([Food? food]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditFoodPage(food: food)),
    );
    if (result == true) {
      _fetchFoods();
    }
  }

  void _navigateToRandomPage() {
    if (_foods.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ยังไม่มีรายการอาหาร'),
          content: const Text('เพิ่มเมนูอาหารก่อน แล้วกลับมาสุ่มอีกครั้งนะ'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('ตกลง'),
            ),
          ],
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RandomFoodPage(foods: List<Food>.from(_foods)),
      ),
    );
  }

  double _sidePadding(double width) {
    if (width <= _maxContentWidth) {
      return 16;
    }
    return (width - _maxContentWidth) / 2;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('รายการอาหารแนะนำ'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'รีเฟรช',
            onPressed: _fetchFoods,
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: _pageGradient),
        child: SafeArea(child: _buildBody()),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            onPressed: _navigateToRandomPage,
            icon: const Icon(Icons.casino),
            label: const Text('สุ่มเมนู'),
            heroTag: 'random_food_button',
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: () => _navigateToAddEditPage(),
            tooltip: 'เพิ่มอาหาร',
            heroTag: 'add_food_button',
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _CenteredMessage(message: _error!);
    }
    if (_foods.isEmpty) {
      return const _CenteredMessage(
        message: 'ยังไม่มีรายการอาหาร\nเพิ่มเมนูสุดโปรดได้เลยที่ปุ่มด้านล่าง!',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = _sidePadding(constraints.maxWidth);
        return RefreshIndicator(
          onRefresh: _fetchFoods,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              12,
              horizontalPadding,
              math.max(160, MediaQuery.of(context).padding.bottom + 120),
            ),
            itemCount: _foods.length,
            itemBuilder: (context, index) {
              final food = _foods[index];
              final heroTag = heroTagForFood(food);
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.94, end: 1),
                duration: Duration(milliseconds: 260 + index * 40),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _navigateToAddEditPage(food),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Hero(
                            tag: heroTag,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                food.imageUrl,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 64,
                                  height: 64,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.18),
                                  child: const Icon(
                                    Icons.restaurant_menu,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  food.name,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  food.category,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '⭐ ${food.rating.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => _showDeleteConfirmation(food),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(Food food) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text('ต้องการลบ "${food.name}" ใช่หรือไม่'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (food.id != null) {
                _deleteFood(food.id!);
              }
            },
            child: const Text('ลบ', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  final String message;

  const _CenteredMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
