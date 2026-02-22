import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'vendor_dashboard_page.dart';

class VendorStoreSetupPage extends StatefulWidget {
  const VendorStoreSetupPage({super.key});

  @override
  State<VendorStoreSetupPage> createState() => _VendorStoreSetupPageState();
}

class _VendorStoreSetupPageState extends State<VendorStoreSetupPage> {
  final TextEditingController storeNameController = TextEditingController();

  bool isLoading = false;

  // ---------------- PROVIDER TYPE ----------------
  String providerType = 'Individual'; // Individual / Shop

  // ---------------- CATEGORY ----------------
  String? selectedParentCategory;
  final List<String> parentCategories = [
    'Beauty & Personal Care',
    'Fitness & Wellness',
    'Coaching & Skill Development',
    'Spiritual Guidance & Personal Growth',
  ];

  // ---------------- SUB-CATEGORIES ----------------
  final Map<String, List<String>> subCategoryMap = {
    'Beauty & Personal Care': [
      'Makeup Services',
      'Hair Services',
      'Skin & Facial Care',
      'Grooming & Body Care',
      'Nail & Lash Services',
      'Spa & Wellness Body Treatments',
    ],
    'Fitness & Wellness': [
      'Personal Fitness Training',
      'Yoga & Mindfulness',
      'Dance & Movement Fitness',
      'Nutrition & Diet Consulting',
      'Physiotherapy & Rehab',
      'Martial Arts & Combat Sports',
      'Kids Fitness & Activity',
      'Group Fitness & Bootcamps',
    ],
    'Coaching & Skill Development': [
      'Music & Singing Training',
      'Dance Training',
      'Art & Creative Skills',
      'Photography & Content Skills',
      'Public Speaking & Personality Growth',
    ],
    'Spiritual Guidance & Personal Growth': [
      'Tarot Reading',
      'Astrology & Numerology',
      'Spiritual Guidance & Healing',
      'Life & Personal Coaching',
      'Energy & Manifestation Practices',
    ],
  };

  final List<String> selectedSubCategories = [];

  // ---------------- SERVICE MODES ----------------
  final Map<String, bool> serviceModes = {
    'Online': false,
    'Home Service': false,
    'At Provider Location': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Your Business'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Business Type'),
            _providerTypeSelector(),

            const SizedBox(height: 24),

            _sectionTitle('Business Name'),
            TextField(
              controller: storeNameController,
              decoration: const InputDecoration(
                hintText: 'Enter your store / brand name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            _sectionTitle('Main Category'),
            _parentCategorySelector(),

            if (selectedParentCategory != null) ...[
              const SizedBox(height: 24),
              _sectionTitle('Services You Offer'),
              _subCategorySelector(),
            ],

            const SizedBox(height: 24),

            _sectionTitle('Service Modes'),
            _serviceModeSelector(),

            const SizedBox(height: 36),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _saveStore,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  'Continue',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- UI HELPERS ----------------

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _providerTypeSelector() {
    return Wrap(
      spacing: 12,
      children: ['Individual', 'Shop'].map((type) {
        return ChoiceChip(
          label: Text(type),
          selected: providerType == type,
          onSelected: (_) {
            setState(() => providerType = type);
          },
        );
      }).toList(),
    );
  }

  Widget _parentCategorySelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: parentCategories.map((category) {
        return ChoiceChip(
          label: Text(category),
          selected: selectedParentCategory == category,
          onSelected: (_) {
            setState(() {
              selectedParentCategory = category;
              selectedSubCategories.clear();
            });
          },
        );
      }).toList(),
    );
  }

  Widget _subCategorySelector() {
    final subCategories = subCategoryMap[selectedParentCategory] ?? [];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: subCategories.map((sub) {
        final selected = selectedSubCategories.contains(sub);
        return FilterChip(
          label: Text(sub),
          selected: selected,
          onSelected: (value) {
            setState(() {
              value
                  ? selectedSubCategories.add(sub)
                  : selectedSubCategories.remove(sub);
            });
          },
        );
      }).toList(),
    );
  }

  Widget _serviceModeSelector() {
    return Column(
      children: serviceModes.keys.map((mode) {
        return CheckboxListTile(
          title: Text(mode),
          value: serviceModes[mode],
          onChanged: (value) {
            setState(() => serviceModes[mode] = value ?? false);
          },
        );
      }).toList(),
    );
  }

  // ---------------- SAVE STORE ----------------

  Future<void> _saveStore() async {
    final storeName = storeNameController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (storeName.isEmpty ||
        selectedParentCategory == null ||
        selectedSubCategories.isEmpty ||
        !serviceModes.containsValue(true)) {
      _showError('Please complete all fields');
      return;
    }

    if (user == null) {
      _showError('User not authenticated');
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('stores').add({
        'ownerId': user.uid,
        'storeName': storeName,
        'providerType': providerType,
        'parentCategory': selectedParentCategory,
        'subCategories': selectedSubCategories,
        'modes': serviceModes.entries
            .where((e) => e.value)
            .map((e) => e.key)
            .toList(),
        'rating': 0,
        'createdAt': Timestamp.now(),
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const VendorDashboardPage()),
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ---------------- ERROR ----------------

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
