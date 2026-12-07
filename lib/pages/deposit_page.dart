import 'package:flutter/material.dart';
import '../models/shop_model.dart';
import '../services/deposit_service.dart';
import 'transaction_detail_page.dart';

class DepositPage extends StatefulWidget {
  final ShopModel shop;

  const DepositPage({super.key, required this.shop});

  @override
  State<DepositPage> createState() => _DepositPageState();
}

class _DepositPageState extends State<DepositPage> {
  final _depositService = DepositService();
  final _weightController = TextEditingController();
  final _noteController = TextEditingController();

  List<String> _acceptedCategories = [];
  bool _loadingCategories = true;
  bool _isSubmitting = false;
  double _weightKg = 0;

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _chipGreen = Color(0xFF1F6B2B);
  static const _ctaGreen = Color(0xFF6BA81E);
  static const _borderGreen = Color(0xFF9AC96B);
  static const _bgLight = Color(0xFFF9FAF8);
  static const _textDark = Color(0xFF141814);

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _weightController.addListener(_onWeightChanged);
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _depositService.fetchShopCategoryNames(widget.shop.id);
      if (!mounted) return;
      setState(() {
        _acceptedCategories = cats;
        _loadingCategories = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _acceptedCategories = ['Sisa buah', 'Sisa sayuran', 'Sisa makanan'];
        _loadingCategories = false;
      });
    }
  }

  void _onWeightChanged() {
    final normalized = _weightController.text.replaceAll(',', '.').trim();
    final parsed = double.tryParse(normalized) ?? 0;
    setState(() {
      _weightKg = parsed < 0 ? 0 : parsed;
    });
  }

  void _selectPresetWeight(double kg) {
    final formatted = kg == kg.roundToDouble()
        ? kg.toInt().toString()
        : kg.toString().replaceAll('.', ',');
    _weightController.text = formatted;
    _weightController.selection = TextSelection.fromPosition(
      TextPosition(offset: _weightController.text.length),
    );
  }

  int get _estimatedEarned => (_weightKg * widget.shop.price).round();

  Future<void> _submitDeposit() async {
    if (_weightKg <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan estimasi berat sampah terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final txId = await _depositService.createDeposit(
        shopId: widget.shop.id,
        estimateWeight: _weightKg,
        estimateEarned: _estimatedEarned,
        note: _noteController.text,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => TransactionDetailPage(transactionId: txId),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal deposit: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _weightController.removeListener(_onWeightChanged);
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addressText = (widget.shop.address != null && widget.shop.address!.trim().isNotEmpty)
        ? widget.shop.address!.trim()
        : (widget.shop.linkAddress ?? 'Lokasi drop point');

    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: _textDark),
                  ),
                  const Expanded(
                    child: Text(
                      'Enter Waste Weight',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _primaryGreen,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.shop.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            addressText,
                            style: const TextStyle(fontSize: 14, color: Color(0xFF232823)),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                widget.shop.isOpen ? 'Open' : 'Close',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: widget.shop.isOpen
                                      ? _primaryGreen
                                      : const Color(0xFF9EA59E),
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Text('•', style: TextStyle(color: Color(0xFF9EA59E))),
                              ),
                              Text(
                                'Closes at ${widget.shop.close}',
                                style: const TextStyle(fontSize: 14, color: Color(0xFF232823)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'This drop-off accepts organic waste such as:',
                            style: TextStyle(fontSize: 13.5, color: Color(0xFF3A443A)),
                          ),
                          const SizedBox(height: 10),
                          if (_loadingCategories)
                            const SizedBox(
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2, color: _primaryGreen),
                            )
                          else if (_acceptedCategories.isEmpty)
                            const Text(
                              'Semua kategori organik umum',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _acceptedCategories.map((cat) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: _chipGreen,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    cat,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Waste Weight',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Final weight is entered by the officer upon weighing.',
                            style: TextStyle(fontSize: 13, color: Color(0xFF6B726B)),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _weightController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: _textDark,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: '0',
                                    isDense: true,
                                    enabledBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(color: Color(0xFF8C948C), width: 1.4),
                                    ),
                                    focusedBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(color: _primaryGreen, width: 2),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'kg',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFB5BBB5),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              (0.5, '0,5 kg'),
                              (1.0, '1 kg'),
                              (2.0, '2 kg'),
                              (5.0, '5 kg'),
                            ].map((preset) {
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 3),
                                  child: OutlinedButton(
                                    onPressed: () => _selectPresetWeight(preset.$1),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: _textDark,
                                      side: const BorderSide(color: _borderGreen),
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    child: Text(
                                      preset.$2,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Text(
                                'Estimated coins earned: ',
                                style: TextStyle(fontSize: 13.5, color: Color(0xFF232823)),
                              ),
                              Text(
                                '$_estimatedEarned ',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: _primaryGreen,
                                ),
                              ),
                              Image.asset(
                                'assets/images/orgle_coin.png',
                                width: 18,
                                height: 18,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.monetization_on,
                                  size: 18,
                                  color: _primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _infoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Note',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Give a note to the officer at drop point.',
                            style: TextStyle(fontSize: 13, color: Color(0xFF6B726B)),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: _borderGreen),
                            ),
                            child: TextField(
                              controller: _noteController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Enter your note here...',
                                hintStyle: TextStyle(color: _borderGreen, fontSize: 14),
                                icon: Icon(Icons.assignment_outlined, color: Color(0xFF9EA59E)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 15, color: Color(0xFF8C948C)),
                      SizedBox(width: 6),
                      Text(
                        'This result is an estimate, not the final result.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF8C948C)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitDeposit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _ctaGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            )
                          : const Text(
                              'DEPOSIT NOW',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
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

  Widget _infoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderGreen, width: 1.1),
      ),
      child: child,
    );
  }
}