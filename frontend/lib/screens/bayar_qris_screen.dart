import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../utils/currency_format.dart';

class BayarQrisScreen extends StatefulWidget {
  final int idIuran;
  final int nominal;
  final String periode;

  const BayarQrisScreen({
    super.key,
    required this.idIuran,
    required this.nominal,
    required this.periode,
  });

  @override
  State<BayarQrisScreen> createState() => _BayarQrisScreenState();
}

class _BayarQrisScreenState extends State<BayarQrisScreen> {
  final _api = ApiService();
  XFile? _pickedFile;
  Uint8List? _imageBytes;
  bool _isUploading = false;

  Future<void> _pilihGambar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _pickedFile = picked;
        _imageBytes = bytes;
      });
    }
  }

  Future<void> _kirimBukti() async {
    if (_pickedFile == null || _imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan unggah foto bukti transfer terlebih dahulu!')),
      );
      return;
    }

    setState(() => _isUploading = true);
    try {
      final formData = FormData.fromMap({
        'id_iuran': widget.idIuran,
        'nominal': widget.nominal,
        'bukti_pembayaran': MultipartFile.fromBytes(
          _imageBytes!,
          filename: _pickedFile!.name,
        ),
      });

      final response = await _api.client.post('/pembayaran/qris', data: formData);

      if (response.statusCode == 201 && response.data['status'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.data['message']), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      }
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Gagal mengunggah bukti pembayaran';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1D4ED8);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Bayar Iuran via QRIS', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  const Text('KAS KELAS SI-4A', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Pindai kode QRIS dengan e-wallet atau m-banking', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.qr_code_2, size: 170, color: Colors.black87),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Tagihan (${widget.periode})', style: const TextStyle(color: Colors.black54)),
                      Text(
                        CurrencyFormat.toIdr(widget.nominal),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryBlue),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Bukti Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pilihGambar,
              child: Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: primaryBlue.withValues(alpha: 0.4), width: 1.5),
                ),
                child: _imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.cloud_upload_outlined, size: 36, color: primaryBlue),
                          SizedBox(height: 8),
                          Text('Unggah Bukti Transfer', style: TextStyle(fontWeight: FontWeight.bold, color: primaryBlue)),
                          SizedBox(height: 4),
                          Text('Format JPG atau PNG, maksimal 5 MB', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isUploading ? null : _kirimBukti,
                icon: const Icon(Icons.check_circle_outline),
                label: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Kirim Bukti Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}