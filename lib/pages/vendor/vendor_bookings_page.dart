import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VendorBookingsPage extends StatefulWidget {
  const VendorBookingsPage({super.key});

  @override
  State<VendorBookingsPage> createState() => _VendorBookingsPageState();
}

class _VendorBookingsPageState extends State<VendorBookingsPage> {
  String? storeId;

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

  @override
  Widget build(BuildContext context) {
    if (storeId == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text('Your Bookings'),
      ),

      // ❗ REMOVED orderBy(createdAt) → NO CRASH
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .where('storeId', isEqualTo: storeId)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Something went wrong'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final bookings = snapshot.data!.docs;

          if (bookings.isEmpty) {
            return const Center(
              child: Text(
                'No bookings yet',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final data =
              bookings[index].data() as Map<String, dynamic>;
              return _bookingCard(data);
            },
          );
        },
      ),
    );
  }

  // ================= BOOKING CARD =================

  Widget _bookingCard(Map<String, dynamic> data) {
    // SAFE timestamp handling
    final Timestamp? ts = data['createdAt'];
    final DateTime date =
    ts != null ? ts.toDate() : DateTime.now();

    final List services =
    List.from(data['services'] ?? []);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // DATE
          Text(
            '📅 ${_formatDate(date)}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          // SERVICES
          ...services.map(
                (s) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• ${s['name']}  ₹${s['price']}',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),

          const Divider(height: 20),

          // USER + STATUS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'User: ${data['userId'].substring(0, 6)}...',
                style: const TextStyle(color: Colors.grey),
              ),
              Chip(
                label: Text(
                  data['status'] ?? 'pending',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor:
                data['status'] == 'confirmed'
                    ? Colors.green
                    : Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
