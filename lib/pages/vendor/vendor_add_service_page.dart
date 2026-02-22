import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VendorAddServicePage extends StatefulWidget {
  const VendorAddServicePage({super.key});

  @override
  State<VendorAddServicePage> createState() => _VendorAddServicePageState();
}

class _VendorAddServicePageState extends State<VendorAddServicePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController bufferController = TextEditingController();
  final TextEditingController capacityController = TextEditingController();

  String? storeId;
  String? selectedSubCategory;
  String sessionType = 'One-on-One';
  bool isLoading = false;

  // ---------------- SERVICE MODES ----------------
  final Map<String, bool> serviceModes = {
    'Online': false,
    'Home Service': false,
    'At Provider Location': false,
  };

  // ---------------- SUB-CATEGORIES (TEMP STATIC) ----------------
  final List<String> subCategories = [
    'Makeup Services',
    'Hair Services',
    'Skin & Facial Care',
    'Yoga & Mindfulness',
    'Personal Fitness Training',
    'Dance Training',
    'Tarot Reading',
    'Astrology & Numerology',
    'Life Coaching',
    'Meditation',
  ];

  @override
  void initState() {
    super.initState();
    _loadStoreId();
  }

  // ================= LOAD STORE =================

  Future<void> _loadStoreId() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('stores')
        .where('ownerId', isEqualTo: user.uid)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      setState(() {
        storeId = snapshot.docs.first.id;
      });
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Service'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _inputField('Service Name', nameController),
          const SizedBox(height: 12),

          _inputField(
            'Price (₹)',
            priceController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),

          _inputField(
            'Duration (minutes)',
            durationController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),

          _inputField(
            'Buffer Time (minutes)',
            bufferController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),

          _sectionTitle('Service Category'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: subCategories.map((sub) {
              return ChoiceChip(
                label: Text(sub),
                selected: selectedSubCategory == sub,
                onSelected: (_) {
                  setState(() => selectedSubCategory = sub);
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          _sectionTitle('Session Type'),
          Wrap(
            spacing: 10,
            children: ['One-on-One', 'Group / Workshop'].map((type) {
              return ChoiceChip(
                label: Text(type),
                selected: sessionType == type,
                onSelected: (_) {
                  setState(() => sessionType = type);
                },
              );
            }).toList(),
          ),

          if (sessionType == 'Group / Workshop') ...[
            const SizedBox(height: 12),
            _inputField(
              'Group Capacity',
              capacityController,
              keyboardType: TextInputType.number,
            ),
          ],

          const SizedBox(height: 24),

          _sectionTitle('Service Mode'),
          Column(
            children: serviceModes.keys.map((mode) {
              return CheckboxListTile(
                title: Text(mode),
                value: serviceModes[mode],
                onChanged: (value) {
                  setState(() => serviceModes[mode] = value ?? false);
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : _saveService,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                'Save Service',
                style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= SAVE SERVICE =================

  Future<void> _saveService() async {
    final name = nameController.text.trim();
    final price = int.tryParse(priceController.text);
    final duration = int.tryParse(durationController.text);
    final bufferTime = int.tryParse(bufferController.text);
    final capacity = int.tryParse(capacityController.text);

    if (name.isEmpty ||
        price == null ||
        duration == null ||
        bufferTime == null ||
        selectedSubCategory == null ||
        storeId == null ||
        !serviceModes.containsValue(true)) {
      _showError('Please complete all fields');
      return;
    }

    if (sessionType == 'Group / Workshop' && capacity == null) {
      _showError('Please enter group capacity');
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('services').add({
        'storeId': storeId,
        'name': name,
        'subCategory': selectedSubCategory,
        'price': price,
        'duration': duration,
        'bufferTime': bufferTime,
        'sessionType': sessionType,
        'groupCapacity': sessionType == 'Group / Workshop' ? capacity : 1,
        'modes': serviceModes.entries
            .where((e) => e.value)
            .map((e) => e.key)
            .toList(),
        'createdAt': Timestamp.now(),
      });

      Navigator.pop(context);
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ================= HELPERS =================

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _inputField(
      String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
      }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
