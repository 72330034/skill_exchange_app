import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
//import 'dart:typed_data';

/// Only import dart:html for web
/// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class ExamListScreen extends StatefulWidget {
  final int courseId;
  final String type;
  const ExamListScreen({super.key, required this.courseId, required this.type});

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  List exams = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchExams();
  }

  fetchExams() async {
    final url =
        "http://skillexchange.onlinewebshop.net/htdocs/api/exams_files.php?course_id=${widget.courseId}&type=${widget.type}";
    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        setState(() {
          exams = jsonDecode(res.body);
          loading = false;
        });
      } else {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to load exams")));
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error connecting to server")));
    }
  }

  /// Cross-platform download/view
  downloadAndOpen(String fileName) async {
    final url = "http://skillexchange.onlinewebshop.net/htdocs/api/files.php/$fileName";

    if (kIsWeb) {
      // Web → open in new tab
      html.window.open(url, "_blank");
    } else {
      // Mobile → download & open
      try {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$fileName');

        if (await file.exists()) {
          await OpenFile.open(file.path);
        } else {
          final res = await http.get(Uri.parse(url));
          await file.writeAsBytes(res.bodyBytes);
          await OpenFile.open(file.path);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to open file")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 166, 201, 237), // simple background
      appBar: AppBar(
        title: Text("${widget.type.toUpperCase()} Exams"),
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: ListView.builder(
                itemCount: exams.length,
                itemBuilder: (context, index) {
                  final exam = exams[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => downloadAndOpen(exam['file']),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Icon
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D47A1).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.description,
                              color: Color(0xFF0D47A1),
                              size: 26,
                            ),
                          ),

                          const SizedBox(width: 18),

                          // Exam name & file
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exam['name'],
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0D47A1),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "File: ${exam['file']}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF0D47A1),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // View & Download buttons
                          IconButton(
                            icon: const Icon(Icons.visibility, color: Colors.blue),
                            onPressed: () => downloadAndOpen(exam['file']),
                          ),
                          IconButton(
                            icon: const Icon(Icons.download, color: Colors.blue),
                            onPressed: () => downloadAndOpen(exam['file']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
