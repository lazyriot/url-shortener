import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const new({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final TextEditingController urlController = TextEditingController();
  String? error;
  String? success;
  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  void shortenurl() {
    final url = urlController.text.trim();
    if (url.isEmpty) {
      setState(() {
        error = "Please enter a URL";
        success = null;
      });
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        (uri.scheme != "http" && uri.scheme != "https")) {
      setState(() {
        error = "Please enter a valid url";
        success = null;
      });
      return;
    }
    setState(() {
      error = null;
      success = "URL is valid";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(77, 205, 205, 205),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Card(
                margin: EdgeInsets.all(16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    children: [
                      Text(
                        "Convert your long URLs into short",
                        style: TextStyle(fontSize: 24, color: Colors.blueGrey),
                      ),
                      SizedBox(height: 20),
                      TextField(
                        onChanged: (value) {
                          setState(() {
                            error = null;
                          });
                        },
                        controller: urlController,
                        autocorrect: false,
                        keyboardType: TextInputType.url,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 18,
                          ),
                          hintText: "https://example.com/your-long-url",
                          prefixIcon: Icon(Icons.link_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      SizedBox(height: 22),
                      ElevatedButton(
                        onPressed: () {
                          shortenurl();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            93,
                            160,
                            194,
                          ),
                          minimumSize: const Size(200, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Generate short URL",
                          style: TextStyle(color: Colors.white, fontSize: 22),
                        ),
                      ),
                      SizedBox(height: 10),
                      if (error != null)
                        Text(error!, style: const TextStyle(color: Colors.red))
                      else if (success != null)
                        Text(
                          success!,
                          style: const TextStyle(color: Colors.green),
                        ),
                      SizedBox(height: 12),
                      const Text("Shortened URL: "),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
