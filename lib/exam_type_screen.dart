import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'exam_list_screen.dart'; // next screen

class ExamTypeScreen extends StatefulWidget {
  final int courseId;
  const ExamTypeScreen({super.key, required this.courseId});

  @override
  State<ExamTypeScreen> createState() => _ExamTypeScreenState();
}

class _ExamTypeScreenState extends State<ExamTypeScreen> {
  List types = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchExamTypes();
  }

  fetchExamTypes() async {
    final url =
        "http://skillexchange.onlinewebshop.net/htdocs/api/exams.php?course_id=${widget.courseId}";
    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        setState(() {
          types = jsonDecode(res.body);
          loading = false;
        });
      } else {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to load exam types")));
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error connecting to server")));
    }
  }

  String typeLabel(String type) {
    switch (type) {
      case 'mid':
        return 'Midterm';
      case 'final':
        return 'Final';
      case 'quiz':
        return 'Quiz';
      default:
        return type;
    }
  }

  @override
 Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 184, 210, 236), // simple background
      appBar: AppBar(
        title: const Text("Exam Types"),
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: ListView.builder(
                itemCount: types.length,
                itemBuilder: (context, index) {
                  final examType = types[index]['type'];

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExamListScreen(
                            courseId: widget.courseId,
                            type: examType,
                          ),
                        ),
                      );
                    },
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
                              Icons.assignment,
                              color: Color(0xFF0D47A1),
                              size: 26,
                            ),
                          ),

                          const SizedBox(width: 18),

                          // Exam type name
                          Expanded(
                            child: Text(
                              typeLabel(examType),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: Color.fromARGB(221, 110, 178, 237),
                              ),
                            ),
                          ),

                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Color.fromARGB(255, 116, 191, 237),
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