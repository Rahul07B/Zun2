import 'package:flutter/material.dart';
import '../models/service.dart';
import 'auth_page.dart';
import 'booking_confirmation_page.dart';

class ServiceConfigurationPage extends StatefulWidget {
  final String storeId; // ✅ ADD THIS
  final String storeName;
  final List<Service> services;

  const ServiceConfigurationPage({
    super.key,
    required this.storeId, // ✅ REQUIRED
    required this.storeName,
    required this.services,
  });

  @override
  State<ServiceConfigurationPage> createState() =>
      _ServiceConfigurationPageState();
}

class _ServiceConfigurationPageState
    extends State<ServiceConfigurationPage> {
  final Map<Service, DateTime?> selectedDates = {};

  @override
  void initState() {
    super.initState();
    for (final s in widget.services) {
      selectedDates[s] = null;
    }
  }

  bool get isValid =>
      selectedDates.values.every((date) => date != null);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text('Configure Services'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: isValid ? _continueFlow : null,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Continue',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: widget.services.map(_serviceCard).toList(),
      ),
    );
  }

  Widget _serviceCard(Service service) {
    final selectedDate = selectedDates[service];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        title: Text(
          service.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          selectedDate == null
              ? '⏱ ${service.duration} mins • ₹${service.price}'
              : '📅 ${_formatDate(selectedDate)} • ⏱ ${service.duration} mins • ₹${service.price}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.calendar_today),
          onPressed: () async {
            final date = await showDatePicker(
              context: context,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 30)),
              initialDate: DateTime.now(),
            );
            if (date != null) {
              setState(() => selectedDates[service] = date);
            }
          },
        ),
      ),
    );
  }

  // ================= FLOW =================

  void _continueFlow() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AuthPage(
          onSuccess: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BookingConfirmationPage(
                  storeId: widget.storeId, // ✅ PASS IT
                  storeName: widget.storeName,
                  services: widget.services,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
