import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const new({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final TextEditingController urlController = TextEditingController();
  String? error;
  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextField(
            onChanged: (value) {
              setState(() {
                error = null;
              });
            },
            controller: urlController,
            decoration: InputDecoration(
              hintText: "Paste original url...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              final url = urlController.text.trim();
              if(url.isEmpty){
                setState(() {
                  error = "Please enter a URL";
                });
                return;
              }
              final uri = Uri.tryParse(url);
              if(uri==null || !uri.hasScheme || uri.host.isEmpty || (uri.scheme != "http" && uri.scheme != "https")){
                setState(() {
                  error = "Please enter a valid url";
                });
                return;
              }
              setState(() {
                error = null;
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey),
            child: Text("Generate shorted url"),
          ),
          SizedBox(height: 10,),
          Text('$error', style: TextStyle(color: Colors.redAccent),),
          SizedBox(height: 12,),
          Text("Shorted URL: ")
        ],
      ),
    );
  }
}
