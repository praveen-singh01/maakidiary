import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/presentation/home_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController(text: 'Aarav');
  DateTime _dob = DateTime(2026, 8, 29);
  String _gender = 'male';
  final _weight = TextEditingController(text: '3.1');
  String _delivery = 'normal';
  bool _vegetarian = true;
  bool _egg = false;
  String _cuisine = 'north_indian';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      final data = await api.post('/children', data: {
        'name': _name.text.trim(),
        'dob': _dob.toIso8601String().sliceDate,
        'gender': _gender,
        'birthWeightKg': double.parse(_weight.text.trim()),
        'deliveryType': _delivery,
        'location': 'India',
        'diet': {
          'vegetarian': _vegetarian,
          'eggAllowed': _egg,
          'allergies': <String>[],
          'cuisineRegion': _cuisine,
        },
      });
      final id = data['child']['id'] as String;
      ref.invalidate(childrenProvider);
      ref.read(activeChildIdProvider.notifier).state = id;
      if (!mounted) return;
      context.go('/home');
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Child profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Tell us about your baby', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('We’ll personalize Today’s 6 from day one.', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Baby name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date of birth'),
              subtitle: Text(_dob.toIso8601String().sliceDate),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dob,
                  firstDate: DateTime(2019),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _dob = picked);
              },
            ),
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: const [
                DropdownMenuItem(value: 'male', child: Text('Male')),
                DropdownMenuItem(value: 'female', child: Text('Female')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (v) => setState(() => _gender = v ?? 'male'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weight,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Birth weight (kg)'),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                if (n == null || n < 0.5 || n > 8) return 'Enter a valid weight';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _delivery,
              decoration: const InputDecoration(labelText: 'Delivery'),
              items: const [
                DropdownMenuItem(value: 'normal', child: Text('Normal')),
                DropdownMenuItem(value: 'c_section', child: Text('C-section')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (v) => setState(() => _delivery = v ?? 'normal'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Vegetarian family'),
              value: _vegetarian,
              onChanged: (v) => setState(() => _vegetarian = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Egg allowed'),
              value: _egg,
              onChanged: (v) => setState(() => _egg = v),
            ),
            DropdownButtonFormField<String>(
              value: _cuisine,
              decoration: const InputDecoration(labelText: 'Cuisine region'),
              items: const [
                DropdownMenuItem(value: 'north_indian', child: Text('North Indian')),
                DropdownMenuItem(value: 'south_indian', child: Text('South Indian')),
                DropdownMenuItem(value: 'gujarati', child: Text('Gujarati')),
                DropdownMenuItem(value: 'bengali', child: Text('Bengali')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (v) => setState(() => _cuisine = v ?? 'north_indian'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: _busy ? const CircularProgressIndicator(color: Colors.white) : const Text('Start Today’s 6'),
            ),
          ],
        ),
      ),
    );
  }
}

extension on String {
  String get sliceDate => length >= 10 ? substring(0, 10) : this;
}
