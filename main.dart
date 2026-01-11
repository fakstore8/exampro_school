import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

/* CATATAN PENTING:
  Pastikan sudah menjalankan 'flutterfire configure' atau 
  menambahkan google-services.json ke folder android/app/
*/

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ExamProApp());
}

class ExamProApp extends StatelessWidget {
  const ExamProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ExamPro School',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF002366), // Navy Blue
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LoginScreen(),
    );
  }
}

// -------------------------------------------------------------------------
// UI: LOGIN SCREEN
// -------------------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() => _isLoading = true);
    try {
      // Logika Login:
      // 1. Cari Student_ID di Firestore untuk mendapatkan Email mapping
      // 2. Auth dengan Email/Password
      // 3. Verifikasi Device ID
      
      // Simulasi navigasi ke Exam Screen
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ExamView(examId: "EXAM_2024_01")),
        );
      }
    } catch (e) {
      _showError("Gagal Login: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              const Icon(Icons.school, size: 80, color: Color(0xFF002366)),
              const SizedBox(height: 16),
              const Text("EXAMPRO", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF002366))),
              const Text("Secure Examination System"),
              const SizedBox(height: 40),
              TextField(
                controller: _idController,
                decoration: const InputDecoration(labelText: "Student ID", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF002366)),
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("MASUK", style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------------
// UI: EXAM VIEW (WITH ANTI-CHEATING)
// -------------------------------------------------------------------------
class ExamView extends StatefulWidget {
  final String examId;
  const ExamView({super.key, required this.examId});

  @override
  State<ExamView> createState() => _ExamViewState();
}

class _ExamViewState extends State<ExamView> with WidgetsBindingObserver {
  int _secondsRemaining = 5400; // 90 Menit default
  Timer? _timer;
  int _currentQuestionIndex = 0;
  final Map<int, String> _answers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
    // Blokir screenshot secara programatik (memerlukan plugin screen_protector)
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // DETEKSI SISWA KELUAR APLIKASI
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _reportViolation("Aplikasi di-minimize atau pindah fokus.");
    }
  }

  void _reportViolation(String reason) {
    // Kirim log ke Firestore secara diam-diam
    print("Pelanggaran Terdeteksi: $reason");
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        _finishExam();
      }
    });
  }

  void _finishExam() {
    // Logic auto-submit
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Ujian Selesai"),
        content: const Text("Waktu habis atau Anda telah mengirim jawaban."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Blokir tombol Back Android
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color(0xFF002366),
          title: Text("Sisa Waktu: ${_formatTime(_secondsRemaining)}", style: const TextStyle(color: Colors.white)),
          actions: [
            TextButton(
              onPressed: _finishExam,
              child: const Text("SELESAI", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            )
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Pertanyaan ${_currentQuestionIndex + 1} dari 40", style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 10),
                    const Text(
                      "Berikut ini yang merupakan komponen utama dari sistem keamanan jaringan adalah...",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 30),
                    _buildOption("A", "Firewall"),
                    _buildOption("B", "Mouse"),
                    _buildOption("C", "Keyboard"),
                    _buildOption("D", "Monitor"),
                  ],
                ),
              ),
            ),
            _buildNavigationGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(String code, String text) {
    bool isSelected = _answers[_currentQuestionIndex] == code;
    return InkWell(
      onTap: () => setState(() => _answers[_currentQuestionIndex] = code),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF002366).withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? const Color(0xFF002366) : Colors.transparent),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: isSelected ? const Color(0xFF002366) : Colors.white,
              child: Text(code, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 12)),
            ),
            const SizedBox(width: 12),
            Text(text, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SizedBox(
        height: 60,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 40,
          itemBuilder: (context, index) {
            bool isDone = _answers.containsKey(index);
            bool isCurrent = _currentQuestionIndex == index;
            return GestureDetector(
              onTap: () => setState(() => _currentQuestionIndex = index),
              child: Container(
                width: 45,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: isCurrent ? const Color(0xFF002366) : (isDone ? Colors.green : Colors.grey[200]),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  "${index + 1}",
                  style: TextStyle(color: (isCurrent || isDone) ? Colors.white : Colors.black),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    int m = seconds ~/ 60;
    int s = seconds % 60;
    return "$m:${s.toString().padLeft(2, '0')}";
  }
}
