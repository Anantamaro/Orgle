import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/scanik_service.dart';
import 'scan_result_page.dart';

class ScanikPage extends StatefulWidget {
  const ScanikPage({super.key});

  @override
  State<ScanikPage> createState() => _ScanikPageState();
}

class _ScanikPageState extends State<ScanikPage> {
  final ImagePicker _picker = ImagePicker();
  final ScanikService _scanikService = ScanikService();

  Uint8List? _selectedBytes;
  String _mimeType = 'image/jpeg';
  bool _isScanning = false;

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _darkPanel = Color(0xFF16281A);

  Future<void> _pickFromGallery() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final ext = file.path.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'image/png' : 'image/jpeg';

    if (!mounted) return;
    setState(() {
      _selectedBytes = bytes;
      _mimeType = mime;
    });
  }

  Future<void> _handleScan() async {
    if (_selectedBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih gambar dari Gallery terlebih dahulu')),
      );
      return;
    }

    setState(() => _isScanning = true);
    try {
      final result = await _scanikService.analyzeImage(
        imageBytes: _selectedBytes!,
        mimeType: _mimeType,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ScanResultPage(
            imageBytes: _selectedBytes!,
            result: result,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan gagal: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.chevron_left, color: Colors.black87),
                    label: const Text(
                      'Back',
                      style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'SCANIK',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _primaryGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 76),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                color: const Color(0xFFF1F2F1),
                child: _selectedBytes != null
                    ? Image.memory(_selectedBytes!, fit: BoxFit.cover)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_search_rounded, size: 64, color: _primaryGreen),
                          const SizedBox(height: 12),
                          const Text(
                            'Pilih foto dari Gallery lalu tekan Scan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF3A443A),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            Container(
              width: double.infinity,
              color: _darkPanel,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isScanning ? null : _pickFromGallery,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isScanning ? null : _handleScan,
                      icon: _isScanning
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.center_focus_strong_rounded),
                      label: Text(_isScanning ? 'Scanning...' : 'Scan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}