import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service.dart';

class BookingConfirmationPage extends StatelessWidget {
  final String storeId; // ✅ REQUIRED
  final String storeName;
  final List<Service> services;

  const BookingConfirmationPage({
    super.key,
    required this.storeId,
    required this.storeName,
    required this.services,
  });

  int get totalPrice =>
      services.fold(0, (sum, s) => sum + s.price);

  int get totalDuration =>
      services.fold(0, (sum, s) => sum + s.duration);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text('Confirm Booking'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => _confirmBooking(context),
            child: const Text(
              'Confirm Booking',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _storeHeader(),
            const SizedBox(height: 16),
            const Text(
              'Selected Services',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Expanded(child: _serviceList()),
            _summaryCard(),
          ],
        ),
      ),
    );
  }

  // ================= UI =================

  Widget _storeHeader() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Text('🏬', style: TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              storeName,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceList() {
    return ListView.separated(
      itemCount: services.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final service = services[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  service.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '₹${service.price}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryCard() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${services.length} services',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '⏱ $totalDuration mins',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            '₹$totalPrice',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ================= FIRESTORE SAVE (FIXED) =================

  Future<void> _confirmBooking(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showError(context, 'User not logged in');
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('bookings').add({
        // 🔑 REQUIRED FOR BOTH SIDES
        'userId': user.uid,
        'storeId': storeId,

        // DISPLAY
        'storeName': storeName,

        // SERVICES
        'services': services.map((s) => {
          'name': s.name,
          'price': s.price,
          'duration': s.duration,
        }).toList(),

        // TOTALS
        'totalPrice': totalPrice,
        'totalDuration': totalDuration,

        // STATUS
        'status': 'confirmed',

        // META
        'createdAt': FieldValue.serverTimestamp(),
      });

      _showSuccess(context);
    } catch (e) {
      _showError(context, e.toString());
    }
  }

  // ================= DIALOGS =================

  void _showSuccess(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('🎉 Booking Confirmed'),
        content: const Text(
          'Your service has been successfully booked.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
