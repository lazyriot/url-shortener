
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:short_url/server/server.dart';

const Color bg = Color(0xFF111315);
const Color surface = Color(0xFF1B1E21);
const Color borderColor = Color(0xFF303438);
const Color accent = Color(0xFF7AA2F7);
const Color primaryText = Color(0xFFE8EAED);
const Color mutedText = Color(0xFF9299A1);

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final TextEditingController urlController = TextEditingController();

  String? error;
  String? success;
  String? shortUrl;
  String? errorMessage;

  List<dynamic> urls = [];

  bool isLoading = true;
  bool isCreating = false;

  @override
  void initState() {
    super.initState();
    fetchurls();
  }

  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  bool validateUrl(String url) {
    final uri = Uri.tryParse(url);

    return uri != null &&
        uri.hasScheme &&
        uri.host.isNotEmpty &&
        (uri.scheme == "http" || uri.scheme == "https");
  }

  Future<void> fetchurls() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.geturl();

      if (!mounted) return;

      setState(() {
        isLoading = false;

        if (result["success"]) {
          urls = result["data"];
        } else {
          errorMessage = result["message"];
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = "Something went wrong: $e";
      });
    }
  }


  Future<void> deleteUrl(dynamic item) async {
  final urlId = int.tryParse(item["id"].toString());

  if (urlId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Invalid URL ID")),
    );
    return;
  }

  // Ask for confirmation
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: surface,
      title: const Text(
        "Delete URL?",
        style: TextStyle(color: primaryText),
      ),
      content: const Text(
        "Are you sure you want to delete this shortened URL?",
        style: TextStyle(color: mutedText),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            "Delete",
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
      ],
    ),
  );

  if (confirm != true) return;

  try {
    final result = await ApiService.deleteUrl(urlId);

    if (!mounted) return;

    if (result["success"]) {
      await fetchurls();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("URL deleted successfully"),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result["message"])),
      );
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Something went wrong: $e")),
    );
  }
}

  Future<void> shortenurl() async {
    final originalUrl = urlController.text.trim();

    if (originalUrl.isEmpty) {
      setState(() {
        error = "Please enter a URL";
        success = null;
        shortUrl = null;
      });
      return;
    }

    if (!validateUrl(originalUrl)) {
      setState(() {
        error = "Please enter a valid URL";
        success = null;
        shortUrl = null;
      });
      return;
    }

    setState(() {
      error = null;
      success = null;
      shortUrl = null;
      isCreating = true;
    });

    try {
      final result = await ApiService.createurl(originalUrl);

      if (!mounted) return;

      if (result["success"]) {
        final data = result["data"];

        setState(() {
          success = "Your link is ready.";
          shortUrl = "${ApiService.BaseUrl}/${data["short_code"]}";
          urlController.clear();
          isCreating = false;
        });

        await fetchurls();
      } else {
        setState(() {
          error = result["message"];
          isCreating = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = "Something went wrong: $e";
        isCreating = false;
      });
    }
  }

  Future<void> copyUrl(String url) async {
    await Clipboard.setData(ClipboardData(text: url));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Copied to clipboard"),
        backgroundColor: surface,
        behavior: SnackBarBehavior.floating,
        width: 250,
      ),
    );
  }

  Widget urlCard(dynamic item) {
    final originalUrl = item["original_url"]?.toString() ?? "";
    final shortCode = item["short_code"]?.toString() ?? "";
    final clicks =
        (item["clicks"] ?? item["click_count"] ?? 0).toString();

    final generatedUrl = "${ApiService.BaseUrl}/$shortCode";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            originalUrl,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: mutedText,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: SelectableText(
                  generatedUrl,
                  style: const TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => copyUrl(generatedUrl),
                icon: const Icon(Icons.copy_rounded, size: 19),
                color: mutedText,
                tooltip: "Copy link",
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(color: borderColor, height: 1),
          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                size: 17,
                color: mutedText,
              ),
              const SizedBox(width: 7),
              Text(
                "$clicks clicks",
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed:() { deleteUrl(item);},
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                ),
                tooltip: "Delete",
                color: Colors.redAccent,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: primaryText,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: mutedText,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        titleSpacing: 24,
        title: const Text(
          "shortener.",
          style: TextStyle(
            color: primaryText,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            onPressed: fetchurls,
            icon: const Icon(Icons.refresh_rounded),
            color: mutedText,
            tooltip: "Refresh",
          ),
          const SizedBox(width: 12),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 35, 20, 40),
            children: [

              // Header
              const Text(
                "Make your links shorter.",
                style: TextStyle(
                  color: primaryText,
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.8,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Paste a long URL and get a shorter one to share.",
                style: TextStyle(
                  color: mutedText,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 30),

              // URL input section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Paste your URL",
                      style: TextStyle(
                        color: primaryText,
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 14),

                    TextField(
                      controller: urlController,
                      autocorrect: false,
                      keyboardType: TextInputType.url,
                      style: const TextStyle(
                        color: primaryText,
                        fontSize: 14,
                      ),
                      onChanged: (value) {
                        setState(() {
                          error = null;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "https://example.com/your-long-url",
                        hintStyle: const TextStyle(
                          color: Color(0xFF666D75),
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.link_rounded,
                          color: mutedText,
                          size: 20,
                        ),
                        filled: true,
                        fillColor: bg,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 17,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(
                            color: borderColor,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(
                            color: accent,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isCreating ? null : shortenurl,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: bg,
                          disabledBackgroundColor: accent.withValues(alpha: 0.5),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: isCreating
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: bg,
                                ),
                              )
                            : const Text(
                                "Shorten URL",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),

                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        error!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 13,
                        ),
                      ),
                    ],

                    if (success != null && shortUrl != null) ...[
                      const SizedBox(height: 20),
                      const Divider(color: borderColor),
                      const SizedBox(height: 12),

                      const Text(
                        "Your shortened link",
                        style: TextStyle(
                          color: mutedText,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SelectableText(
                                shortUrl!,
                                style: const TextStyle(
                                  color: accent,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => copyUrl(shortUrl!),
                              icon: const Icon(Icons.copy_rounded),
                              color: mutedText,
                              tooltip: "Copy",
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // URL history heading
              Row(
                children: [
                  Expanded(
                    child: sectionTitle(
                      "Your links",
                      "Manage the links you've shortened.",
                    ),
                  ),
                  Text(
                    "${urls.length} links",
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // URL history
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: accent,
                      strokeWidth: 2,
                    ),
                  ),
                )

              else if (errorMessage != null)
                Center(
                  child: Column(
                    children: [
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: mutedText),
                      ),
                      TextButton(
                        onPressed: fetchurls,
                        child: const Text("Try again"),
                      ),
                    ],
                  ),
                )

              else if (urls.isEmpty)
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.link_off_rounded,
                        color: mutedText,
                        size: 30,
                      ),
                      SizedBox(height: 12),
                      Text(
                        "No links yet",
                        style: TextStyle(
                          color: primaryText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Your shortened URLs will appear here.",
                        style: TextStyle(
                          color: mutedText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                )

              else
                ...urls.map((item) => urlCard(item)),
            ],
          ),
        ),
      ),
    );
  }
}
