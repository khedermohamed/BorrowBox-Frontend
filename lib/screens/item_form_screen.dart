import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/auth_provider.dart';
import '../widgets/common.dart';

class ItemFormScreen extends StatefulWidget {
  final Item? item; 
  const ItemFormScreen({super.key, this.item});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.item?.title ?? '');
  late final TextEditingController _description = TextEditingController(text: widget.item?.description ?? '');
  late final TextEditingController _category = TextEditingController(text: widget.item?.category ?? '');
  late final TextEditingController _rate = TextEditingController(text: widget.item?.dailyRate.toString() ?? '');
  late final TextEditingController _location = TextEditingController(text: widget.item?.pickupLocation ?? '');
  
  
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  String? _currentImageUrl; 
  bool _imageChanged = false;
  
  bool _busy = false;
  bool _uploadingImage = false;
  String? _error;

  final ImagePicker _picker = ImagePicker();

  static const _categories = ['Electronics', 'Tools', 'Sports', 'Camping', 'Music', 'Other'];

  @override
  void initState() {
    super.initState();
    _currentImageUrl = widget.item?.imageUrl;
  }

  @override
  void dispose() {
    _title.dispose(); _description.dispose(); _category.dispose();
    _rate.dispose(); _location.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = image.name;
          _imageChanged = true;
          _error = null;
        });
      }
    } catch (e) {
      setState(() => _error = 'Failed to pick image. Please try again.');
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageBytes = null;
      _selectedImageName = null;
      _currentImageUrl = null;
      _imageChanged = true;
      _error = null;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    
    final api = context.read<AuthProvider>().api;
    
    try {
      
      String? imageUrl = _currentImageUrl;
      
      if (_imageChanged && _selectedImageBytes != null && _selectedImageName != null) {
        setState(() => _uploadingImage = true);
        try {
          imageUrl = await api.uploadImage(_selectedImageBytes!, _selectedImageName!);
        } finally {
          if (mounted) setState(() => _uploadingImage = false);
        }
      } else if (_imageChanged && _selectedImageBytes == null) {
        
        imageUrl = null;
      }
      
      
      final payload = {
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'category': _category.text.trim(),
        'dailyRate': double.tryParse(_rate.text.trim()) ?? 0,
        'pickupLocation': _location.text.trim(),
        'imageUrl': imageUrl,
      };
      
      if (widget.item == null) {
        await api.createItem(
          title: payload['title'] as String,
          description: payload['description'] as String,
          category: payload['category'] as String,
          dailyRate: payload['dailyRate'] as double,
          pickupLocation: payload['pickupLocation'] as String,
          imageUrl: payload['imageUrl'] as String?,
        );
      } else {
        await api.updateItem(widget.item!.itemId,
          title: payload['title'] as String,
          description: payload['description'] as String,
          category: payload['category'] as String,
          dailyRate: payload['dailyRate'] as double,
          pickupLocation: payload['pickupLocation'] as String,
          imageUrl: payload['imageUrl'] as String?,
        );
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.item == null ? 'Listing published.' : 'Listing updated.')));
        Navigator.pop(context, true);
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.item != null;
    final cs = Theme.of(context).colorScheme;
    
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit listing' : 'New listing')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outline.withValues(alpha: 0.2)),
            ),
            child: _buildImagePreview(cs),
          ),
          const SizedBox(height: 12),
          
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _pickImage,
                  icon: const Icon(Icons.image),
                  label: Text(_selectedImageBytes != null || _currentImageUrl != null 
                      ? 'Change image' 
                      : 'Add image'),
                ),
              ),
              if (_selectedImageBytes != null || _currentImageUrl != null) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _busy ? null : _removeImage,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.error,
                  ),
                  child: const Icon(Icons.delete_outline),
                ),
              ],
            ],
          ),
          
          const SizedBox(height: 24),
          
          TextFormField(
            controller: _title,
            decoration: fieldDecoration('Title', hint: 'e.g. Scientific Calculator', icon: Icons.title),
            validator: (v) {
              final t = v?.trim() ?? '';
              if (t.isEmpty) return 'Title is required.';
              if (t.length > 150) return 'Max 150 characters.';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            minLines: 2, maxLines: 4,
            decoration: fieldDecoration('Description', hint: 'Condition, what is included, …', icon: Icons.description_outlined),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _category.text.isEmpty ? _categories.first : _category.text,
            decoration: fieldDecoration('Category', icon: Icons.category_outlined),
            items: [for (final c in _categories) DropdownMenuItem(value: c, child: Text(c))],
            onChanged: (v) => _category.text = v ?? '',
            validator: (v) => (v == null || v.isEmpty) ? 'Pick a category.' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _rate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: fieldDecoration('Daily rate', hint: 'e.g. 100', icon: Icons.payments_outlined),
            validator: (v) {
              final d = double.tryParse(v?.trim() ?? '');
              if (d == null) return 'Enter a number.';
              if (d < 0) return 'Rate cannot be negative.';
              if (d > 999999999) return 'Rate is too large.';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _location,
            decoration: fieldDecoration('Pickup location', hint: 'e.g. Library front desk', icon: Icons.place_outlined),
            validator: (v) {
              final t = v?.trim() ?? '';
              if (t.isEmpty) return 'Pickup location is required.';
              if (t.length > 255) return 'Max 255 characters.';
              return null;
            },
          ),
          
          if (_uploadingImage) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Text('Uploading image...', style: TextStyle(color: cs.primary)),
              ],
            ),
          ],
          
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(editing ? 'Save changes' : 'Publish listing'),
          ),
        ]),
      ),
    );
  }

  Widget _buildImagePreview(ColorScheme cs) {
    if (_selectedImageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(
              _selectedImageBytes!,
              fit: BoxFit.cover,
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'New',
                  style: TextStyle(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          _currentImageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image_outlined, size: 48, color: cs.outline),
                const SizedBox(height: 8),
                Text('Failed to load image', style: TextStyle(color: cs.outline)),
              ],
            ),
          ),
        ),
      );
    } else {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined, size: 48, color: cs.outline),
            const SizedBox(height: 8),
            Text('No image selected', style: TextStyle(color: cs.outline)),
            const SizedBox(height: 4),
            Text('Tap "Add image" to select', 
                style: TextStyle(color: cs.outline, fontSize: 12)),
          ],
        ),
      );
    }
  }
}
