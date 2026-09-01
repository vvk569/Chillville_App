import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../models/category.dart';
import '../providers/menu_provider.dart';
import '../theme/app_colors.dart';

class AdminItemFormScreen extends StatefulWidget {
  final MenuItem? item;           // null → add mode
  final CategorySlug? initialCategory;

  const AdminItemFormScreen({super.key, this.item, this.initialCategory});

  @override
  State<AdminItemFormScreen> createState() => _AdminItemFormScreenState();
}

class _AdminItemFormScreenState extends State<AdminItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _emojiCtrl;

  late CategorySlug _category;
  late bool _popular;
  late bool _isAvailable;
  late String _itemId;
  String? _pickedImagePath;
  bool _saving = false;
  bool _uploading = false;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final it = widget.item;
    _nameCtrl  = TextEditingController(text: it?.name ?? '');
    _descCtrl  = TextEditingController(text: it?.description ?? '');
    _priceCtrl = TextEditingController(
        text: it != null ? (it.priceInCents / 100).toStringAsFixed(2) : '');
    _emojiCtrl = TextEditingController(text: it?.emoji ?? '');
    _category    = it?.categorySlug ?? widget.initialCategory ?? CategorySlug.boba;
    _popular     = it?.popular ?? false;
    _isAvailable = it?.isAvailable ?? true;
    _itemId      = it?.id ?? 'custom_${DateTime.now().millisecondsSinceEpoch}';
    if (it?.imagePath != null && !it!.imagePath!.startsWith('assets/')) {
      _pickedImagePath = it.imagePath;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose();
    _priceCtrl.dispose(); _emojiCtrl.dispose();
    super.dispose();
  }

  // ── Photo picker ────────────────────────────────────────────────────────────

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
        source: source, imageQuality: 85, maxWidth: 1200);
    if (picked == null) return;
    setState(() => _uploading = true);
    try {
      final ref = FirebaseStorage.instance
          .ref('item_images/${_itemId}_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(File(picked.path));
      final url = await _getDownloadUrlWithRetry(ref);
      setState(() => _pickedImagePath = url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Photo upload failed: $e')),
        );
      }
    } finally {
      setState(() => _uploading = false);
    }
  }

  // A freshly-uploaded object's metadata can briefly be unqueryable right
  // after putFile() completes, so getDownloadURL() may throw
  // storage/object-not-found for an instant even though the upload
  // succeeded. Retry a few times before giving up.
  Future<String> _getDownloadUrlWithRetry(Reference ref) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await ref.getDownloadURL();
      } on FirebaseException catch (e) {
        if (e.code != 'object-not-found' || attempt >= 3) rethrow;
        await Future.delayed(Duration(milliseconds: 400 * (attempt + 1)));
      }
    }
  }

  void _showPhotoSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 36, height: 4, margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.textPrimary),
              title: const Text('Choose from Library', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () { Navigator.pop(ctx); _pickPhoto(ImageSource.gallery); },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppColors.textPrimary),
              title: const Text('Take a Photo', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () { Navigator.pop(ctx); _pickPhoto(ImageSource.camera); },
            ),
            if (_pickedImagePath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.dangerText),
                title: const Text('Remove Photo', style: TextStyle(color: AppColors.dangerText, fontWeight: FontWeight.w600)),
                onTap: () { Navigator.pop(ctx); setState(() => _pickedImagePath = null); },
              ),
            const SizedBox(height: 8),
          ]),
        ),
      ),
    );
  }

  // ── Save ────────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final menu = context.read<MenuProvider>();
    final priceInCents =
        (double.parse(_priceCtrl.text.trim()) * 100).round();
    final emoji = _emojiCtrl.text.trim().isNotEmpty
        ? _emojiCtrl.text.trim()
        : _category.emoji;

    String? finalImage = _pickedImagePath ?? widget.item?.imagePath;

    if (_isEdit) {
      await menu.updateItem(widget.item!.copyWith(
        categorySlug: _category,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        priceInCents: priceInCents,
        emoji: emoji,
        popular: _popular,
        imagePath: finalImage,
        isAvailable: _isAvailable,
      ));
    } else {
      await menu.addItem(MenuItem(
        id: _itemId,
        categorySlug: _category,
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        priceInCents: priceInCents,
        emoji: emoji,
        popular: _popular,
        imagePath: finalImage,
        isAvailable: _isAvailable,
      ));
    }

    setState(() => _saving = false);
    if (mounted) Navigator.pop(context);
  }

  // ── Delete ──────────────────────────────────────────────────────────────────

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item',
            style: TextStyle(fontFamily: 'PlayfairDisplay', fontWeight: FontWeight.w700)),
        content: Text('Remove "${widget.item!.name}" from the menu?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.dangerText, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<MenuProvider>().deleteItem(widget.item!.id);
    if (mounted) Navigator.pop(context);
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Item' : 'New Item'),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cta)),
            )
          else
            TextButton(
              onPressed: _save,
              child: const Text('Save',
                  style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.cta, fontSize: 16)),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(children: [

            // ── Photo ─────────────────────────────────────────────────────
            GestureDetector(
              onTap: _showPhotoSheet,
              child: Container(
                height: 200,
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                decoration: BoxDecoration(
                  color: _category.color,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [BoxShadow(color: _category.color.withValues(alpha: 0.4), blurRadius: 14, offset: const Offset(0, 6))],
                ),
                clipBehavior: Clip.hardEdge,
                child: Stack(alignment: Alignment.center, children: [
                  if (_uploading)
                    const Positioned.fill(
                      child: Center(child: CircularProgressIndicator(color: Colors.white)),
                    )
                  else if (_pickedImagePath != null && _pickedImagePath!.startsWith('https://'))
                    Positioned.fill(child: Image.network(_pickedImagePath!, fit: BoxFit.cover))
                  else if (_pickedImagePath != null)
                    Positioned.fill(child: Image.file(File(_pickedImagePath!), fit: BoxFit.cover))
                  else if (widget.item?.imagePath != null &&
                      widget.item!.imagePath!.startsWith('assets/'))
                    Positioned.fill(child: Image.asset(widget.item!.imagePath!, fit: BoxFit.cover))
                  else
                    Text(
                      _emojiCtrl.text.trim().isNotEmpty ? _emojiCtrl.text.trim() : _category.emoji,
                      style: const TextStyle(fontSize: 72),
                    ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.35)],
                          stops: const [0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.camera_alt_outlined, size: 16, color: AppColors.textPrimary),
                        SizedBox(width: 6),
                        Text('Tap to change photo',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),

            // ── Basic Info ────────────────────────────────────────────────
            _Section(title: 'Basic Info', children: [
              _Label('Item Name'),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'e.g. Matcha Latte'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              _Label('Category'),
              DropdownButtonFormField<CategorySlug>(
                initialValue: _category,
                decoration: const InputDecoration(),
                items: categoryOrder.map((s) => DropdownMenuItem(
                  value: s,
                  child: Row(children: [
                    Text(s.emoji), const SizedBox(width: 10),
                    Text(s.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                )).toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),
              _Label('Price'),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                decoration: const InputDecoration(hintText: '0.00', prefixText: '\$ '),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Price is required';
                  final n = double.tryParse(v.trim());
                  if (n == null || n <= 0) return 'Enter a valid price';
                  return null;
                },
              ),
            ]),

            // ── Description ───────────────────────────────────────────────
            _Section(title: 'Description', children: [
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Describe the item — ingredients, flavors, preparation…',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Description is required' : null,
              ),
            ]),

            // ── Appearance ────────────────────────────────────────────────
            _Section(title: 'Appearance', children: [
              _Label('Emoji Icon  (optional — defaults to category emoji)'),
              TextFormField(
                controller: _emojiCtrl,
                decoration: InputDecoration(hintText: _category.emoji),
                onChanged: (_) => setState(() {}),
              ),
            ]),

            // ── Settings ──────────────────────────────────────────────────
            _Section(title: 'Settings', children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(children: [
                  _ToggleRow(
                    icon: '⭐', label: 'Popular Item',
                    subtitle: 'Show in the Popular section on the home screen',
                    value: _popular,
                    onChanged: (v) => setState(() => _popular = v),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _ToggleRow(
                    icon: '✅', label: 'Available in Menu',
                    subtitle: 'Uncheck to hide this item from customers',
                    value: _isAvailable,
                    onChanged: (v) => setState(() => _isAvailable = v),
                  ),
                ]),
              ),
            ]),

            // ── Save ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_isEdit ? 'Save Changes' : 'Add to Menu'),
                ),
              ),
            ),

            // ── Delete ────────────────────────────────────────────────────
            if (_isEdit)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _delete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.dangerText,
                      side: const BorderSide(color: AppColors.dangerText),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    ),
                    child: const Text('Delete Item',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

// ── Private helper widgets ──────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 18,
                fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        ...children,
      ]),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
              color: AppColors.textSecondary, letterSpacing: 0.5),
        ),
      );
}

class _ToggleRow extends StatelessWidget {
  final String icon, label, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({required this.icon, required this.label,
      required this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.3)),
        ])),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.cta,
        ),
      ]),
    );
  }
}
