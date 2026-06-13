import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/mantra.dart';
import '../../providers/mantra_provider.dart';
import '../../providers/preferences_provider.dart';
import '../../widgets/test_recitation_widget.dart';

// ── Devanagari-only input formatter ──────────────────────────────────────────

/// Allows only Devanagari Unicode characters (U+0900–U+097F), whitespace,
/// newlines, and traditional Sanskrit punctuation (। ॥ ॐ ँ ़).
/// Any Latin, numeric, or other script characters are silently rejected.
class DevanagariInputFormatter extends TextInputFormatter {
  // Devanagari block: U+0900–U+097F
  // Including: vowels, consonants, matras, anusvara, visarga, chandrabindu,
  // avagraha (ऽ), danda (।), double danda (॥), OM (ॐ), nukta (़)
  static final _allowed = RegExp(
    r'^[\u0900-\u097F\s]+$',
    unicode: true,
  );

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty || _allowed.hasMatch(text)) {
      return newValue;
    }
    // Strip out any character not in the allowed set, preserve cursor
    final filtered = text.replaceAll(
      RegExp(r'[^\u0900-\u097F\s]', unicode: true),
      '',
    );
    // If nothing changed, return old to avoid cursor jump
    if (filtered == oldValue.text) return oldValue;
    return TextEditingValue(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }
}

class AddEditMantraScreen extends ConsumerStatefulWidget {
  const AddEditMantraScreen({super.key, this.mantra});

  final Mantra? mantra;

  @override
  ConsumerState<AddEditMantraScreen> createState() =>
      _AddEditMantraScreenState();
}

class _AddEditMantraScreenState extends ConsumerState<AddEditMantraScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _textController;
  late final TextEditingController _customCountController;

  int? _selectedPreset;
  bool _isCustom = false;
  bool _isSaving = false;

  bool get isEditing => widget.mantra != null;

  @override
  void initState() {
    super.initState();
    final m = widget.mantra;
    _nameController = TextEditingController(text: m?.name ?? '');
    _textController = TextEditingController(text: m?.text ?? '');
    _customCountController = TextEditingController();

    if (m != null) {
      if (AppConstants.presetCounts.contains(m.targetCount)) {
        _selectedPreset = m.targetCount;
      } else {
        _isCustom = true;
        _customCountController.text = m.targetCount.toString();
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _textController.dispose();
    _customCountController.dispose();
    super.dispose();
  }

  int? get _resolvedCount {
    if (_isCustom) {
      return int.tryParse(_customCountController.text.trim());
    }
    return _selectedPreset;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final count = _resolvedCount;
    if (count == null || count <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or enter a repeat count')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      if (isEditing) {
        final updated = widget.mantra!.copyWith(
          name: _nameController.text.trim(),
          text: _textController.text.trim(),
          targetCount: count,
          updatedAt: DateTime.now(),
        );
        await ref.read(mantraListProvider.notifier).save(updated);
      } else {
        await ref.read(mantraListProvider.notifier).add(
              name: _nameController.text.trim(),
              text: _textController.text.trim(),
              targetCount: count,
            );
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Mantra' : 'Add Mantra'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _sectionLabel('Mantra Name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'e.g. Gayatri Mantra',
              ),
              textCapitalization: TextCapitalization.words,
              maxLength: 100,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),

            const SizedBox(height: 20),
            _sectionLabel('Mantra Text'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _textController,
              decoration: InputDecoration(
                hintText: 'ॐ भूर्भुव: स्व: तत्सवितुर्वरेण्यं...',
                hintStyle: AppTextStyles.mantraText.copyWith(
                  color: AppColors.textMuted,
                ),
                alignLabelWithHint: true,
              ),
              style: AppTextStyles.mantraText,
              maxLines: 5,
              minLines: 3,
              // Force Devanagari keyboard on Android
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.newline,
              // Real-time character filter — blocks Latin, numerals, symbols
              inputFormatters: [DevanagariInputFormatter()],
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Mantra text is required';
                }
                // Ensure at least some Devanagari is present
                final hasDevanagari = RegExp(
                  r'[\u0900-\u097F]',
                  unicode: true,
                ).hasMatch(v);
                if (!hasDevanagari) {
                  return 'Please enter the mantra in Devanagari (Hindi) script';
                }
                return null;
              },
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.language,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'देवनागरी लिपि में लिखें  (Devanagari script only)',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _sectionLabel('Repeat Count'),
            const SizedBox(height: 12),
            _PresetGrid(
              selected: _isCustom ? null : _selectedPreset,
              isCustomSelected: _isCustom,
              onPreset: (count) => setState(() {
                _selectedPreset = count;
                _isCustom = false;
              }),
              onCustom: () => setState(() {
                _isCustom = true;
                _selectedPreset = null;
              }),
            ),

            if (_isCustom) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _customCountController,
                decoration: const InputDecoration(
                  labelText: 'Custom count',
                  hintText: 'Enter a number',
                  prefixIcon: Icon(Icons.tag),
                ),
                keyboardType: TextInputType.number,
                autofocus: true,
              ),
            ],

            const SizedBox(height: 36),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(isEditing ? 'Save Changes' : 'Save Mantra'),
            ),

            // ── Test Recitation ─────────────────────────────────────────────
            if (_textController.text.trim().isNotEmpty) ...[
              const SizedBox(height: 32),
              const Divider(color: AppColors.border),
              const SizedBox(height: 24),
              Consumer(
                builder: (ctx, ref, _) {
                  final prefs = ref.watch(preferencesProvider).value;
                  return TestRecitationWidget(
                    mantraText: _textController.text.trim(),
                    threshold:
                        prefs?.matchThreshold ?? AppConstants.defaultMatchThreshold,
                  );
                },
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary),
    );
  }
}

// ── Preset Grid ───────────────────────────────────────────────────────────────

class _PresetGrid extends StatelessWidget {
  const _PresetGrid({
    required this.selected,
    required this.isCustomSelected,
    required this.onPreset,
    required this.onCustom,
  });

  final int? selected;
  final bool isCustomSelected;
  final ValueChanged<int> onPreset;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final allItems = [...AppConstants.presetCounts, -1]; // -1 = Custom

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: allItems.map((count) {
        final isCustom = count == -1;
        final isSelected = isCustom ? isCustomSelected : selected == count;
        final label = isCustom ? 'Custom' : '$count';

        return GestureDetector(
          onTap: () => isCustom ? onCustom() : onPreset(count),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.bgCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
