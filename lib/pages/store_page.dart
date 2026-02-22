import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service.dart';
import 'service_configuration_page.dart';

class StorePage extends StatefulWidget {
  final String storeId;
  final String storeName;

  const StorePage({
    super.key,
    required this.storeId,
    required this.storeName,
  });

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final List<Service> selectedServices = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      bottomNavigationBar:
      selectedServices.isEmpty ? null : _bookingTray(),
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(child: _servicesList()),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget _header() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  widget.storeName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Row(
            children: [
              Icon(Icons.star, color: Colors.amber, size: 18),
              SizedBox(width: 4),
              Text('4.7',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(width: 6),
              Text('• Trusted Vendor'),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: const [
              _InfoChip('🏠 Home'),
              _InfoChip('🏢 Studio'),
              _InfoChip('💻 Online'),
            ],
          ),
        ],
      ),
    );
  }

  // ================= SERVICES LIST =================

  Widget _servicesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('services')
          .where('storeId', isEqualTo: widget.storeId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Something went wrong'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(child: Text('No services available'));
        }

        final services = docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return Service(
            id: doc.id,
            name: data['name'],
            duration: data['duration'],
            price: data['price'],
          );
        }).toList();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: services.length,
          itemBuilder: (context, index) {
            final service = services[index];
            final isAdded = selectedServices.contains(service);
            return _serviceCard(service, isAdded);
          },
        );
      },
    );
  }

  Widget _serviceCard(Service service, bool isAdded) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MetaChip('⏱ ${service.duration} mins'),
                    const SizedBox(width: 8),
                    _MetaChip('₹${service.price}'),
                  ],
                ),
              ],
            ),
          ),
          _addButton(isAdded, service),
        ],
      ),
    );
  }

  Widget _addButton(bool isAdded, Service service) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isAdded
              ? selectedServices.remove(service)
              : selectedServices.add(service);
        });
      },
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isAdded ? Colors.grey.shade300 : Colors.black,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          isAdded ? 'Added ✓' : 'Add',
          style: TextStyle(
            color: isAdded ? Colors.black : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ================= BOOKING TRAY =================

  Widget _bookingTray() {
    final totalPrice =
    selectedServices.fold(0, (sum, s) => sum + s.price);
    final totalDuration =
    selectedServices.fold(0, (sum, s) => sum + s.duration);

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 16,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${selectedServices.length} service selected',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '⏱ $totalDuration mins • ₹$totalPrice',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceConfigurationPage(
                      storeId: widget.storeId, // ✅ ADD THIS LINE
                      storeName: widget.storeName,
                      services: selectedServices,
                    ),
                  ),
                );
              },

              child: const Text('Proceed'),
            ),
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
// UI HELPERS

class _InfoChip extends StatelessWidget {
  final String text;
  const _InfoChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String text;
  const _MetaChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}
