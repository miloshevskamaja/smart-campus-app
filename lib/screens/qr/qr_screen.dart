import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/check_in_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/check_in_service.dart';
import '../../utils/app_theme.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );
  final CheckInService _checkInService = CheckInService();

  bool _isProcessing = false;
  bool _torchOn = false;
  CheckInModel? _lastCheckIn;
  String? _errorMessage;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() { _isProcessing = true; _errorMessage = null; _lastCheckIn = null; });

    try {
      final uid = context.read<AuthProvider>().user?.uid ?? '';
      final checkIn = await _checkInService.checkIn(
        userId: uid,
        qrData: barcode!.rawValue!,
      );
      await _scannerController.stop();
      if (mounted) {
        setState(() { _lastCheckIn = checkIn; _isProcessing = false; });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isProcessing = false;
        });
      }
    }
  }

  void _reset() {
    setState(() { _lastCheckIn = null; _errorMessage = null; _isProcessing = false; });
    _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(s.qrTitle, style: const TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _torchOn ? Icons.flash_on : Icons.flash_off,
              color: _torchOn ? Colors.yellow : Colors.white,
            ),
            onPressed: () {
              _scannerController.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
        ],
      ),
      body: _lastCheckIn != null
          ? _buildSuccessView(s)
          : Stack(
              children: [
                MobileScanner(
                  controller: _scannerController,
                  onDetect: _onDetect,
                ),
                _buildOverlay(s),
                if (_isProcessing)
                  const Center(child: CircularProgressIndicator(color: Colors.white)),
                if (_errorMessage != null)
                  Positioned(
                    bottom: 100, left: 24, right: 24,
                    child: _buildErrorBanner(),
                  ),
              ],
            ),
    );
  }

  Widget _buildOverlay(AppStrings s) {
    return Column(
      children: [
        Expanded(
          flex: 2,
          child: Container(
            color: Colors.black54,
            child: Center(
              child: Text(
                s.qrInstruction,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(child: Container(color: Colors.black54, height: 260)),
            Container(
              width: 260, height: 260,
              decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 2)),
              child: Stack(
                children: [_corner(0, 0), _corner(1, 0), _corner(0, 1), _corner(1, 1)],
              ),
            ),
            Expanded(child: Container(color: Colors.black54, height: 260)),
          ],
        ),
        Expanded(
          flex: 3,
          child: Container(
            color: Colors.black54,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  s.qrHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _corner(int h, int v) {
    const size = 20.0;
    const thickness = 3.0;
    return Positioned(
      left: h == 0 ? 0 : null,
      right: h == 1 ? 0 : null,
      top: v == 0 ? 0 : null,
      bottom: v == 1 ? 0 : null,
      child: SizedBox(
        width: size, height: size,
        child: CustomPaint(painter: _CornerPainter(h, v, thickness)),
      ),
    );
  }

  Widget _buildSuccessView(AppStrings s) {
    final c = _lastCheckIn!;
    return Container(
      color: AppTheme.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
              ),
              const SizedBox(height: 24),
              Text(s.qrSuccess,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              _infoCard(c, s),
              const SizedBox(height: 32),
              ElevatedButton(onPressed: _reset, child: Text(s.qrScanAgain)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.pop(),
                child: Text(s.close),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard(CheckInModel c, AppStrings s) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12)],
      ),
      child: Column(
        children: [
          _infoRow(Icons.book_outlined, s.qrSubject, c.subject),
          const Divider(height: 16),
          _infoRow(Icons.person_outline, s.qrLecturer, c.professor),
          const Divider(height: 16),
          _infoRow(Icons.access_time_outlined, s.qrTime,
              '${c.timestamp.hour.toString().padLeft(2, '0')}:${c.timestamp.minute.toString().padLeft(2, '0')}'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.error, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_errorMessage!, style: const TextStyle(color: Colors.white, fontSize: 13)),
          ),
          TextButton(
            onPressed: () => setState(() => _errorMessage = null),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final int h, v;
  final double thickness;
  _CornerPainter(this.h, this.v, this.thickness);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke;
    final path = Path();
    if (h == 0 && v == 0) {
      path.moveTo(size.width, 0);
      path.lineTo(0, 0);
      path.lineTo(0, size.height);
    } else if (h == 1 && v == 0) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    } else if (h == 0 && v == 1) {
      path.moveTo(0, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
