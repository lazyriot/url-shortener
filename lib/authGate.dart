import 'package:flutter/material.dart';
import 'package:short_url/auth/signin.dart';
import 'package:short_url/homepage.dart';
import 'package:short_url/server/server.dart';

class Authgate extends StatelessWidget {
  const Authgate({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: ApiService.checkAuth(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Unable to connect to server"),
                  ElevatedButton(
                    onPressed: () {
                      // Retry by rebuilding AuthGate
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const Authgate(),
                        ),
                      );
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.data == true) {
          return const Homepage();
        }

        return const SigninPage();
      },
    );
  }
}