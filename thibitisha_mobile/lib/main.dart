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
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductScreen()));
              }, 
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
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CryptoScreen()));
              }, 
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

// --- M-PESA SCREEN ---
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

  final String apiUrl = "https://thibitisha.onrender.com"; 

  Future<void> _verifyMpesa() async {
    setState(() { _isLoading = true; _resultVerdict = null; });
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
        setState(() { _resultVerdict = "error"; _resultReasons = ["Failed to connect to server."]; });
      }
    } catch (e) {
      setState(() { _resultVerdict = "error"; _resultReasons = ["Network error: $e"]; });
    } finally {
      setState(() { _isLoading = false; });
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
            TextField(controller: _senderController, decoration: InputDecoration(labelText: 'Sender ID', hintText: 'e.g. MPESA or 0712...', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
            const SizedBox(height: 16),
            TextField(controller: _smsController, maxLines: 4, decoration: InputDecoration(labelText: 'Paste SMS text', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _verifyMpesa,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Verify Message', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
            if (_resultVerdict != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    Color bgColor = _resultVerdict == 'green' ? const Color(0xFFDCFCE7) : (_resultVerdict == 'red' ? const Color(0xFFFEE2E2) : const Color(0xFFFEF9C3));
    Color textColor = _resultVerdict == 'green' ? const Color(0xFF166534) : (_resultVerdict == 'red' ? const Color(0xFF991B1B) : const Color(0xFF854D0E));
    String title = _resultVerdict == 'green' ? '✅ Genuine' : (_resultVerdict == 'red' ? '🚫 Fake / Suspicious' : '⚠️ Check Manually');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: textColor.withOpacity(0.2))),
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
          ..._resultReasons.map((reason) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $reason', style: TextStyle(color: textColor)))),
        ],
      ),
    );
  }
}

// --- PRODUCT SCREEN ---
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  bool _isLoading = false;
  String? _resultVerdict;
  int? _resultScore;
  String? _productName;
  List<dynamic> _resultReasons = [];

  final String apiUrl = "https://thibitisha.onrender.com"; 

  Future<void> _verifyProduct() async {
    setState(() { _isLoading = true; _resultVerdict = null; });
    try {
      final response = await http.post(
        Uri.parse('$apiUrl/products/api/'), 
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "barcode": _barcodeController.text,
          "scanned_text": _textController.text,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _resultVerdict = data['verdict'];
          _resultScore = data['score'];
          _productName = data['product'];
          _resultReasons = data['reasons'];
        });
      } else {
        setState(() { _resultVerdict = "error"; _resultReasons = ["Failed to connect to server."]; });
      }
    } catch (e) {
      setState(() { _resultVerdict = "error"; _resultReasons = ["Network error: $e"]; });
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('🔍 Thibitisha Bidhaa'),
        backgroundColor: const Color(0xFF059669),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(controller: _barcodeController, decoration: InputDecoration(labelText: 'Barcode (optional)', hintText: 'e.g. 6001234567890', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
            const SizedBox(height: 16),
            TextField(controller: _textController, maxLines: 3, decoration: InputDecoration(labelText: 'Label Text (e.g., EXP 12/2025)', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _verifyProduct,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF059669), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Verify Product', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 24),
            if (_resultVerdict != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    Color bgColor = _resultVerdict == 'green' ? const Color(0xFFDCFCE7) : (_resultVerdict == 'red' ? const Color(0xFFFEE2E2) : const Color(0xFFFEF9C3));
    Color textColor = _resultVerdict == 'green' ? const Color(0xFF166534) : (_resultVerdict == 'red' ? const Color(0xFF991B1B) : const Color(0xFF854D0E));
    String title = _resultVerdict == 'green' ? '✅ Genuine' : (_resultVerdict == 'red' ? '🚫 Fake / Suspicious' : '⚠️ Check Manually');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: textColor.withOpacity(0.2))),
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
          const SizedBox(height: 8),
          if (_productName != null) Text('Product: $_productName', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
          const SizedBox(height: 12),
          ..._resultReasons.map((reason) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $reason', style: TextStyle(color: textColor)))),
        ],
      ),
    );
  }
}

// --- CRYPTO SCREEN ---
class CryptoScreen extends StatefulWidget {
  const CryptoScreen({super.key});

  @override
  State<CryptoScreen> createState() => _CryptoScreenState();
}

class _CryptoScreenState extends State<CryptoScreen> {
  final TextEditingController _hashController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  bool _isLoading = false;
  String? _resultVerdict;
  int? _resultScore;
  String? _chain;
  List<dynamic> _resultReasons = [];

  final String apiUrl = "https://thibitisha.onrender.com"; 

  Future<void> _verifyCrypto() async {
    setState(() {
      _isLoading = true;
      _resultVerdict = null;
    });

    try {
      final response = await http.post(
        Uri.parse('$apiUrl/crypto/api/'), 
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "tx_hash": _hashController.text,
          "address": _addressController.text,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _resultVerdict = data['verdict'];
          _resultScore = data['score'];
          _chain = data['chain'];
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
        title: const Text('₿ Thibitisha Crypto'),
        backgroundColor: const Color(0xFF059669),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _hashController,
              decoration: InputDecoration(
                labelText: 'Transaction Hash',
                hintText: '64-hex BTC or 0x + 64-hex ETH',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'Sender Address (optional)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _verifyCrypto,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Verify Hash', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
      title = '✅ Valid Format';
    } else if (_resultVerdict == 'red') {
      bgColor = const Color(0xFFFEE2E2);
      textColor = const Color(0xFF991B1B);
      title = '🚫 Invalid Format';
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
          const SizedBox(height: 8),
          if (_chain != null && _chain != "unknown") 
            Text('Chain: ${_chain!.toUpperCase()}', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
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