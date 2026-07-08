import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/service_locator.dart';
import '../models/diagnosis.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';

class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  File? _selectedImage;
  bool _isAnalyzing = false;
  DiagnosisResult? _result;
  String? _error;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, maxWidth: 1200);
      if (picked == null) return;
      setState(() {
        _selectedImage = File(picked.path);
        _result = null;
        _error = null;
      });
      await _analyze();
    } catch (e) {
      // image_picker can throw on platforms/emulators without a camera
      // configured; surface this rather than failing silently.
      setState(() => _error = 'Could not access camera or gallery on this device.');
    }
  }

  Future<void> _analyze() async {
    if (_selectedImage == null) return;
    setState(() => _isAnalyzing = true);
    final bytes = await _selectedImage!.readAsBytes();
    final result = await ServiceLocator.diagnosis.analyzeImage(bytes);
    setState(() {
      _isAnalyzing = false;
      result.when(
        ok: (data) => _result = data,
        error: (message) => _error = message,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crop and pest diagnosis')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
        children: [
          Text(
            'Photograph an affected leaf, stem, or fruit for an instant assessment.',
            style: AppType.body(size: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.lg),
          if (_selectedImage != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(_selectedImage!, height: 200, width: double.infinity, fit: BoxFit.cover),
            )
          else
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.parchmentDeep,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder, width: 0.75),
              ),
              child: Center(
                child: Icon(Icons.image_outlined, size: 36, color: AppColors.textHint),
              ),
            ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isAnalyzing ? null : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined, size: 16),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isAnalyzing ? null : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 16),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          if (_isAnalyzing)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
              child: Center(child: CircularProgressIndicator(color: AppColors.forest)),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
              child: Text(_error!, style: AppType.body(size: 13, color: AppColors.terracotta)),
            ),
          if (_result != null) _DiagnosisResultCard(result: _result!),
        ],
      ),
    );
  }
}

class _DiagnosisResultCard extends StatelessWidget {
  final DiagnosisResult result;
  const _DiagnosisResultCard({required this.result});

  Color get _severityColor {
    switch (result.severity) {
      case DiagnosisSeverity.severe:
        return AppColors.terracotta;
      case DiagnosisSeverity.moderate:
        return AppColors.clayDeep;
      case DiagnosisSeverity.low:
        return AppColors.forest;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(result.issueName, style: AppType.display(size: 17))),
                Text(result.confidencePercent, style: AppType.data(size: 13, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: _severityColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
              child: Text(result.severityLabel, style: AppType.label(size: 10, color: _severityColor)),
            ),
            const SizedBox(height: AppSpace.md),
            Text(result.description, style: AppType.body(size: 13)),
            const SizedBox(height: AppSpace.md),
            Text('Recommended actions', style: AppType.label()),
            const SizedBox(height: AppSpace.sm),
            ...result.recommendedActions.map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Icon(Icons.circle, size: 5, color: AppColors.forest),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(a, style: AppType.body(size: 13))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Text('Suggested products', style: AppType.label()),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: result.recommendedProducts.map((p) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.parchmentDeep,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(p, style: AppType.body(size: 11, color: AppColors.textSecondary)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
