import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'store_page.dart';

class StoreResultsPage extends StatefulWidget {
  final String parentCategory;
  final String subCategory;

  const StoreResultsPage({
    super.key,
    required this.parentCategory,
    required this.subCategory,
  });

  @override
  State<StoreResultsPage> createState() => _StoreResultsPageState();
}

class _StoreResultsPageState extends State<StoreResultsPage> {
  String sortBy = 'Relevance';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // 🔹 APP BAR
      appBar: AppBar(
        elevation: 0,
        title: Text(widget.subCategory),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: sortBy,
              items: const [
                DropdownMenuItem(value: 'Relevance', child: Text('Relevance')),
                DropdownMenuItem(value: 'Price', child: Text('Lowest Price')),
                DropdownMenuItem(value: 'Rating', child: Text('Top Rated')),
              ],
              onChanged: (value) {
                setState(() => sortBy = value!);
              },
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),

      // 🔹 STORE LIST
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('stores')
            .where('parentCategory', isEqualTo: widget.parentCategory)
            .where('subCategories', arrayContains: widget.subCategory)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No providers available',
                style: TextStyle(fontSize: 15),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          final stores = docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return _StoreCardModel(
              storeId: doc.id,
              storeName: data['storeName'],
              rating: (data['rating'] ?? 4.5).toDouble(),
              startingPrice: data['startingPrice'] ?? 999,
              nextSlot: data['nextAvailableSlot'] ?? 'Today',
              modes: List<String>.from(data['modes'] ?? ['🏢']),
            );
          }).toList();

          // 🔹 BASIC SORTING (can be expanded later)
          if (sortBy == 'Price') {
            stores.sort((a, b) => a.startingPrice.compareTo(b.startingPrice));
          } else if (sortBy == 'Rating') {
            stores.sort((a, b) => b.rating.compareTo(a.rating));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: stores.length,
            itemBuilder: (context, index) {
              return _AnimatedStoreCard(store: stores[index]);
            },
          );
        },
      ),
    );
  }
}

////////////////////////////////////////////////////////////
// STORE CARD UI

class _AnimatedStoreCard extends StatefulWidget {
  final _StoreCardModel store;

  const _AnimatedStoreCard({required this.store});

  @override
  State<_AnimatedStoreCard> createState() => _AnimatedStoreCardState();
}

class _AnimatedStoreCardState extends State<_AnimatedStoreCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StorePage(
              storeId: store.storeId,
              storeName: store.storeName,
            ),
          ),
        );
      },

      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            boxShadow: _pressed
                ? []
                : [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // STORE NAME
              Text(
                store.storeName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              // RATING + MODES
              Row(
                children: [
                  Text('⭐ ${store.rating.toStringAsFixed(1)}'),
                  const SizedBox(width: 10),
                  Text(store.modes.join(' ')),
                ],
              ),

              const SizedBox(height: 10),

              // PRICE + AVAILABILITY
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'From ₹${store.startingPrice}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    store.nextSlot,
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
// MODEL (UI + SORTING)

class _StoreCardModel {
  final String storeId;
  final String storeName;
  final double rating;
  final int startingPrice;
  final String nextSlot;
  final List<String> modes;

  _StoreCardModel({
    required this.storeId,
    required this.storeName,
    required this.rating,
    required this.startingPrice,
    required this.nextSlot,
    required this.modes,
  });
}
