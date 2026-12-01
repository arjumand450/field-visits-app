import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/household.dart';
import '../repositories/household_repository.dart';

class HouseholdFormPage extends StatefulWidget {
  final Household? household;
  const HouseholdFormPage({super.key, this.household});

  @override
  State<HouseholdFormPage> createState() => _HouseholdFormPageState();
}

class _HouseholdFormPageState extends State<HouseholdFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _headName;
  late final TextEditingController _village;
  late final TextEditingController _members;
  late final TextEditingController _phone;
  final _notes = TextEditingController();

  String? _photoPath;

  bool get _isEdit => widget.household != null;

  @override
  void initState() {
    super.initState();
    final h = widget.household;
    _headName = TextEditingController(text: h?.headName ?? '');
    _village = TextEditingController(text: h?.village ?? '');
    _members = TextEditingController(text: h?.memberCount.toString() ?? '');
    _phone = TextEditingController(text: h?.phone ?? '');
  }

  @override
  void dispose() {
    _headName.dispose();
    _village.dispose();
    _members.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _capturePhoto() {
    setState(() {
      _photoPath =
          '/mock/photos/photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final repo = context.read<HouseholdRepository>();
    final existing = widget.household;

    await repo.saveHousehold(
      existing: existing,
      headName: _headName.text.trim(),
      village: _village.text.trim(),
      memberCount: int.parse(_members.text.trim()),
      phone: _phone.text.trim(),
    );

    // A visit is saved only when the user wrote notes or took a photo.
    if (existing != null &&
        (_notes.text.trim().isNotEmpty || _photoPath != null)) {
      await repo.addVisit(
        householdId: existing.id,
        notes: _notes.text.trim(),
        photoPath: _photoPath,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit household' : 'Add household')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _headName,
                decoration: const InputDecoration(
                    labelText: 'Head of household',
                    border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _village,
                decoration: const InputDecoration(
                    labelText: 'Village', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Village is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _members,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Number of members',
                    border: OutlineInputBorder()),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n < 1) return 'Enter a number, 1 or more';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Phone', border: OutlineInputBorder()),
                validator: (v) {
                  final p = (v ?? '').trim();
                  if (p.isEmpty) return 'Phone is required';
                  if (p.length < 7) return 'Phone is too short';
                  return null;
                },
              ),
              if (_isEdit) ...[
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('New visit (optional)',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Visit notes', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _capturePhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Capture photo'),
                ),
                if (_photoPath != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('Photo saved: $_photoPath',
                        style: const TextStyle(fontSize: 12)),
                  ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48)),
                onPressed: _save,
                child: Text(_isEdit ? 'Save changes' : 'Add household'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}