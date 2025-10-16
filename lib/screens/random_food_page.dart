import 'dart:math';

import 'package:flutter/material.dart';

import '../models/food_model.dart';

const double _desktopBreakpoint = 720;
const double _maxCardWidth = 900;
const LinearGradient _backgroundGradient = LinearGradient(
  colors: [Color(0xFFFFF3DA), Color(0xFFFFB347)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

String heroTagForFood(Food food) =>
    'food-image-${food.id ?? food.name}'.replaceAll(' ', '-');

class RandomFoodPage extends StatefulWidget {
  final List<Food> foods;

  const RandomFoodPage({super.key, required this.foods});

  @override
  State<RandomFoodPage> createState() => _RandomFoodPageState();
}

class _RandomFoodPageState extends State<RandomFoodPage> {
  Food? _selectedFood;
  late final Random _random;

  @override
  void initState() {
    super.initState();
    _random = Random();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _pickRandomFood(initial: true),
    );
  }

  @override
  void didUpdateWidget(covariant RandomFoodPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.foods.length != widget.foods.length) {
      _pickRandomFood(initial: true);
    }
  }

  void _pickRandomFood({bool initial = false}) {
    if (!mounted) return;
    if (widget.foods.isEmpty) {
      setState(() => _selectedFood = null);
      if (!initial) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ยังไม่มีเมนูให้สุ่ม กรุณาเพิ่มรายการอาหารก่อน'),
          ),
        );
      }
      return;
    }

    final chosen = widget.foods[_random.nextInt(widget.foods.length)];
    setState(() => _selectedFood = chosen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('สุ่มเมนูอาหาร'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'สุ่มใหม่',
            onPressed: widget.foods.isEmpty ? null : () => _pickRandomFood(),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: _backgroundGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.maxWidth;
              final isWide = availableWidth >= _desktopBreakpoint;
              final maxWidth = availableWidth
                  .clamp(0, _maxCardWidth)
                  .toDouble();

              final child = _selectedFood == null
                  ? const _EmptyRandomFood()
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      layoutBuilder: (child, previous) => child!,
                      child: _RandomFoodContent(
                        key: ValueKey(_selectedFood!.id ?? _selectedFood!.name),
                        food: _selectedFood!,
                        isWide: isWide,
                        onShuffle: () => _pickRandomFood(),
                      ),
                    );

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    child: child,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RandomFoodContent extends StatelessWidget {
  final Food food;
  final bool isWide;
  final VoidCallback onShuffle;

  const _RandomFoodContent({
    super.key,
    required this.food,
    required this.isWide,
    required this.onShuffle,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = food.imageUrl.trim();
    final hasImage = imageUrl.isNotEmpty;
    final cardColor = Theme.of(context).colorScheme.surface;

    final imageWidget = Hero(
      tag: heroTagForFood(food),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: hasImage
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const _FoodPlaceholder(),
                loadingBuilder: (context, child, event) {
                  if (event == null) return child;
                  return const _FoodPlaceholder(isLoading: true);
                },
              )
            : const _FoodPlaceholder(),
      ),
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          food.name,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              avatar: const Icon(Icons.restaurant_menu, size: 18),
              label: Text(food.category),
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.18),
            ),
            Chip(
              avatar: const Icon(Icons.star, color: Colors.amber, size: 18),
              label: Text('${food.rating.toStringAsFixed(1)} คะแนน'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(food.description, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );

    final cardChild = isWide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: AspectRatio(aspectRatio: 4 / 3, child: imageWidget),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: info,
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(aspectRatio: 4 / 3, child: imageWidget),
              Padding(padding: const EdgeInsets.all(16), child: info),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'วันนี้กินอะไรดีนะ?',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.24),
                blurRadius: 25,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: cardChild,
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: onShuffle,
          icon: const Icon(Icons.casino),
          label: const Text('สุ่มเมนูใหม่'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _EmptyRandomFood extends StatelessWidget {
  const _EmptyRandomFood();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: const [
        _FoodPlaceholder(),
        SizedBox(height: 16),
        Text(
          'ยังไม่มีข้อมูลสำหรับการสุ่ม\nกลับไปเพิ่มเมนูก่อนนะ',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ],
    );
  }
}

class _FoodPlaceholder extends StatelessWidget {
  final bool isLoading;
  const _FoodPlaceholder({this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator()
              : Icon(Icons.fastfood, color: Colors.grey.shade400, size: 72),
        ),
      ),
    );
  }
}
