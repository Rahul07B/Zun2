import 'dart:math';
import 'package:flutter/material.dart';
import 'filter_page.dart';

class SubCategoryPage extends StatefulWidget {
  final String parentCategory;

  const SubCategoryPage({
    super.key,
    required this.parentCategory,
  });

  @override
  State<SubCategoryPage> createState() => _SubCategoryPageState();
}

class _SubCategoryPageState extends State<SubCategoryPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subCategories = _getSubCategories(widget.parentCategory);

    return Scaffold(
      backgroundColor: Colors.white,

      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2B2B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.parentCategory,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),

      // ================= BODY =================
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            itemCount: subCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              final item = subCategories[index];
              return _SubCategoryCard(
                title: item.title,
                emoji: item.emoji,
                parentCategory: widget.parentCategory,
              );
            },
          ),
        ),
      ),
    );
  }

  // ================= DATA =================

  List<_SubCategoryItem> _getSubCategories(String category) {
    switch (category) {
      case 'Beauty & Personal Care':
        return [
          _SubCategoryItem('Makeup Services', '💄'),
          _SubCategoryItem('Hair Services', '💇‍♀️'),
          _SubCategoryItem('Skin & Facial Care', '🧴'),
          _SubCategoryItem('Grooming & Body Care', '🛁'),
          _SubCategoryItem('Nail & Lash Services', '💅'),
          _SubCategoryItem('Spa & Body Treatments', '💆‍♀️'),
        ];

      case 'Fitness & Wellness':
        return [
          _SubCategoryItem('Personal Fitness Training', '🏋️'),
          _SubCategoryItem('Yoga & Mindfulness', '🧘'),
          _SubCategoryItem('Dance & Movement Fitness', '💃'),
          _SubCategoryItem('Nutrition & Diet Consulting', '🥗'),
          _SubCategoryItem('Physiotherapy & Rehab', '🩺'),
          _SubCategoryItem('Martial Arts & Self-Defense', '🥋'),
          _SubCategoryItem('Kids Fitness & Activity', '🧒'),
          _SubCategoryItem('Group Fitness & Bootcamps', '🔥'),
        ];

      case 'Coaching & Skill Development':
        return [
          _SubCategoryItem('Music & Singing Training', '🎤'),
          _SubCategoryItem('Dance Training', '🩰'),
          _SubCategoryItem('Art & Creative Skills', '🎨'),
          _SubCategoryItem('Photography & Content Skills', '📸'),
          _SubCategoryItem(
              'Public Speaking & Personality Growth', '🎙️'),
        ];

      case 'Spiritual Guidance & Personal Growth':
        return [
          _SubCategoryItem('Tarot Reading', '🔮'),
          _SubCategoryItem('Astrology & Numerology', '🌙'),
          _SubCategoryItem('Spiritual Healing & Reiki', '✨'),
          _SubCategoryItem('Life & Personal Coaching', '🧭'),
          _SubCategoryItem('Manifestation & Energy Work', '🌟'),
        ];

      default:
        return [];
    }
  }
}

////////////////////////////////////////////////////////////
// SUB CATEGORY CARD (BLACK & WHITE)

class _SubCategoryCard extends StatefulWidget {
  final String title;
  final String emoji;
  final String parentCategory;

  const _SubCategoryCard({
    required this.title,
    required this.emoji,
    required this.parentCategory,
  });

  @override
  State<_SubCategoryCard> createState() => _SubCategoryCardState();
}

class _SubCategoryCardState extends State<_SubCategoryCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FilterPage(
              parentCategory: widget.parentCategory,
              subCategory: widget.title,
            ),
          ),
        );
      },
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white, // ✅ WHITE ONLY
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade300),
            boxShadow: _pressed
                ? []
                : [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 10),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
// MODEL

class _SubCategoryItem {
  final String title;
  final String emoji;

  _SubCategoryItem(this.title, this.emoji);
}
