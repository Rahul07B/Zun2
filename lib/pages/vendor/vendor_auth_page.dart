import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'vendor_store_setup_page.dart';
import 'vendor_dashboard_page.dart';

class VendorAuthPage extends StatefulWidget {
  const VendorAuthPage({super.key});

  @override
  State<VendorAuthPage> createState() => _VendorAuthPageState();
}

class _VendorAuthPageState extends State<VendorAuthPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: Text(isLogin ? 'Vendor Login' : 'Vendor Signup'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 30),
            const Icon(Icons.store, size: 70),
            const SizedBox(height: 20),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Business Email',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 26),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isLoading ? null : _handleAuth,
                child: Text(
                  isLogin ? 'Login as Vendor' : 'Create Vendor Account',
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: () {
                setState(() => isLogin = !isLogin);
              },
              child: Text(
                isLogin
                    ? 'New vendor? Create account'
                    : 'Already a vendor? Login',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= AUTH LOGIC =================

  Future<void> _handleAuth() async {
    setState(() => isLoading = true);

    try {
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      if (email.isEmpty || password.isEmpty) {
        throw 'Email and password cannot be empty';
      }

      UserCredential credential;

      if (isLogin) {
        credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // SAVE ROLE
        await FirebaseFirestore.instance
            .collection('users')
            .doc(credential.user!.uid)
            .set({
          'email': email,
          'role': 'vendor',
          'createdAt': Timestamp.now(),
        });
      }

      // ✅ FIX: CHECK STORE AFTER LOGIN
      await _routeVendor(credential.user!.uid);

    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? 'Authentication failed');
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ================= ROUTING FIX =================

  Future<void> _routeVendor(String uid) async {
    final storeSnapshot = await FirebaseFirestore.instance
        .collection('stores')
        .where('ownerId', isEqualTo: uid)
        .limit(1)
        .get();

    if (storeSnapshot.docs.isEmpty) {
      // ❌ No store → setup
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const VendorStoreSetupPage(),
        ),
      );
    } else {
      // ✅ Store exists → dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const VendorDashboardPage(),
        ),
      );
    }
  }

  // ================= ERROR =================

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
