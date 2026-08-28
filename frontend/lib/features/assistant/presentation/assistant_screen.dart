import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/presentation/home_providers.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _controller = TextEditingController();
  final _messages = <Map<String, String>>[];
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(String childId) async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _messages.add({'role': 'user', 'content': text});
      _controller.clear();
    });
    try {
      final data = await ref.read(apiClientProvider).post(
        '/children/$childId/assistant/messages',
        data: {'content': text},
      );
      final msg = Map<String, dynamic>.from(data['message'] as Map);
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': msg['content'] as String,
          'disclaimer': (msg['disclaimer'] as String?) ?? '',
        });
      });
    } catch (e) {
      setState(() {
        _messages.add({'role': 'assistant', 'content': 'Could not reach assistant: $e'});
      });
    } finally {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(activeChildProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('AI Parent Assistant')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.isEmpty ? 1 : _messages.length,
              itemBuilder: (context, i) {
                if (_messages.isEmpty) {
                  return const SoftHint();
                }
                final m = _messages[i];
                final isUser = m['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                    decoration: BoxDecoration(
                      color: isUser ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m['content'] ?? '', style: TextStyle(color: isUser ? Colors.white : AppColors.textPrimary)),
                        if ((m['disclaimer'] ?? '').isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(m['disclaimer']!, style: TextStyle(color: isUser ? Colors.white70 : AppColors.textSecondary, fontSize: 11)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Ask in English or Hindi…',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                      onSubmitted: (_) {
                        if (child != null) _send(child.id);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: child == null || _sending ? null : () => _send(child.id),
                    style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SoftHint extends StatelessWidget {
  const SoftHint({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(12),
      child: Text(
        'Try: “7 month baby ko breakfast mein kya de sakte hain?”\n\nAnswers are general guidance — not a diagnosis.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}
