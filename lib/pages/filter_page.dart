import 'package:flutter/material.dart';
import 'store_results_page.dart';

class FilterPage extends StatefulWidget {
  final String parentCategory;
  final String subCategory;

  const FilterPage({
    super.key,
    required this.parentCategory,
    required this.subCategory,
  });

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  // ================= FILTER STATE =================

  String mode = 'Any'; // Online / Home / Studio
  RangeValues priceRange = const RangeValues(500, 3000);
  double minRating = 4;
  String gender = 'Any';
  String availability = 'Any';
  String experience = 'Any';

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Filters'),
        elevation: 0,
      ),

      bottomNavigationBar: _applyButton(context),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _infoHeader(),
            const SizedBox(height: 14),

            // ⭐ UNIVERSAL FILTERS
            _modeFilter(),
            _availabilityFilter(),
            _priceFilter(),
            _ratingFilter(),
            _genderFilter(),
            _experienceFilter(),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget _infoHeader() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Text('🔍', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${widget.parentCategory} • ${widget.subCategory}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= MODE =================

  Widget _modeFilter() {
    return _accordion(
      title: 'Service Mode',
      emoji: '🏠',
      child: Wrap(
        spacing: 10,
        children: ['Any', 'Online', 'Home', 'Studio']
            .map((m) => ChoiceChip(
          label: Text(m),
          selected: mode == m,
          onSelected: (_) => setState(() => mode = m),
        ))
            .toList(),
      ),
    );
  }

  // ================= AVAILABILITY =================

  Widget _availabilityFilter() {
    return _accordion(
      title: 'Availability',
      emoji: '📅',
      child: Wrap(
        spacing: 10,
        children: ['Any', 'Today', 'Tomorrow', 'Weekend']
            .map((a) => ChoiceChip(
          label: Text(a),
          selected: availability == a,
          onSelected: (_) => setState(() => availability = a),
        ))
            .toList(),
      ),
    );
  }

  // ================= PRICE =================

  Widget _priceFilter() {
    return _accordion(
      title: 'Price Range',
      emoji: '💰',
      child: Column(
        children: [
          RangeSlider(
            min: 0,
            max: 6000,
            divisions: 12,
            values: priceRange,
            labels: RangeLabels(
              '₹${priceRange.start.toInt()}',
              '₹${priceRange.end.toInt()}',
            ),
            onChanged: (value) {
              setState(() => priceRange = value);
            },
          ),
        ],
      ),
    );
  }

  // ================= RATING =================

  Widget _ratingFilter() {
    return _accordion(
      title: 'Minimum Rating',
      emoji: '⭐',
      child: Slider(
        value: minRating,
        min: 3,
        max: 5,
        divisions: 4,
        label: minRating.toString(),
        onChanged: (value) {
          setState(() => minRating = value);
        },
      ),
    );
  }

  // ================= GENDER =================

  Widget _genderFilter() {
    return _accordion(
      title: 'Provider Gender',
      emoji: '👤',
      child: Wrap(
        spacing: 10,
        children: ['Any', 'Male', 'Female']
            .map((g) => ChoiceChip(
          label: Text(g),
          selected: gender == g,
          onSelected: (_) => setState(() => gender = g),
        ))
            .toList(),
      ),
    );
  }

  // ================= EXPERIENCE =================

  Widget _experienceFilter() {
    return _accordion(
      title: 'Experience',
      emoji: '🧠',
      child: Wrap(
        spacing: 10,
        children: ['Any', '0–1 yr', '1–3 yrs', '3–5 yrs', '5+ yrs']
            .map((e) => ChoiceChip(
          label: Text(e),
          selected: experience == e,
          onSelected: (_) => setState(() => experience = e),
        ))
            .toList(),
      ),
    );
  }

  // ================= ACCORDION =================

  Widget _accordion({
    required String title,
    required String emoji,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        title: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  // ================= APPLY =================

  Widget _applyButton(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StoreResultsPage(
                  parentCategory: widget.parentCategory,
                  subCategory: widget.subCategory,
                ),
              ),
            );
          },
          child: const Text(
            'Show Results',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
