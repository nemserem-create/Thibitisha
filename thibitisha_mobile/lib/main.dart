import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const ThibitishaApp());
}

class ThibitishaApp extends StatelessWidget {
  const ThibitishaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thibitisha',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF059669)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('🛡️ Thibitisha', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF059669),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'What do you want to verify?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
            ),
            const SizedBox(height: 20),
            _buildMenuCard(
              icon: '🔍',
              title: 'Product (Bidhaa)',
              subtitle: 'Check barcodes, expiry dates, and serials',
              onTap: () {}, 
            ),
            _buildMenuCard(
              icon: '💳',
              title: 'M-Pesa SMS',
              subtitle: 'Verify incoming M-Pesa messages',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MpesaScreen()));
              },
            ),
            _buildMenuCard(
              icon: '₿',
              title: 'Crypto Transaction',
              subtitle: 'Check transaction hashes and addresses',
              onTap: () {}, 
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({required String icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: Text(icon, style: const TextStyle(fontSize: 32)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

// --- M-PESA SCREEN WITH API CONNECTION ---
class MpesaScreen extends StatefulWidget {
  const MpesaScreen({super.key});

  @override
  State<MpesaScreen> createState() => _MpesaScreenState();
}

class _MpesaScreenState extends State<MpesaScreen> {
  final TextEditingController _senderController = TextEditingController();
  final TextEditingController _smsController = TextEditingController();
  bool _isLoading = false;
  String? _resultVerdict;
  int? _resultScore;
  List<dynamic> _resultReasons = [];

  // YOUR LIVE RENDER URL
  final String apiUrl = "https://thibitisha.onrender.com"; 

  Future<void> _verifyMpesa() async {
    setState(() {
      _isLoading = true;
      _resultVerdict = null;
    });

    try {
      final response = await http.post(
        Uri.parse('$apiUrl/mpesa/api/'), 
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "sender": _senderController.text,
          "sms_text": _smsController.text,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _resultVerdict = data['verdict'];
          _resultScore = data['score'];
          _resultReasons = data['reasons'];
        });
      } else {
        setState(() {
          _resultVerdict = "error";
          _resultReasons = ["Failed to connect to server."];
        });
      }
    } catch (e) {
      setState(() {
        _resultVerdict = "error";
        _resultReasons = ["Network error: $e"];
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('💳 Thibitisha M-Pesa'),
        backgroundColor: const Color(0xFF059669),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _senderController,
              decoration: InputDecoration(
                labelText: 'Sender ID',
                hintText: 'e.g. MPESA or 0712...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _smsController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Paste SMS text',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _verifyMpesa,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Verify Message', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
            if (_resultVerdict != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    Color bgColor;
    Color textColor;
    String title;

    if (_resultVerdict == 'green') {
      bgColor = const Color(0xFFDCFCE7);
      textColor = const Color(0xFF166534);
      title = '✅ Genuine';
    } else if (_resultVerdict == 'red') {
      bgColor = const Color(0xFFFEE2E2);
      textColor = const Color(0xFF991B1B);
      title = '🚫 Fake / Suspicious';
    } else {
      bgColor = const Color(0xFFFEF9C3);
      textColor = const Color(0xFF854D0E);
      title = '⚠️ Check Manually';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: textColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              if (_resultScore != null) Text('$_resultScore/100', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            ],
          ),
          const SizedBox(height: 12),
          ..._resultReasons.map((reason) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text('• $reason', style: TextStyle(color: textColor)),
          )),
        ],
      ),
    );
  }
}