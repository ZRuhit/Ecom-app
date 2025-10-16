import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Center(
      child: user == null
          ? const Text("No user found")
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person, size: 80, color: Colors.deepPurple),
                const SizedBox(height: 20),
                Text("Email: ${user.email}",
                    style: const TextStyle(fontSize: 18)),
              ],
            ),
    );
  }
}
