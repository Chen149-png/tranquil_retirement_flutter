import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';

class FamilyBindPage extends StatefulWidget {
  const FamilyBindPage({super.key});

  @override
  State<FamilyBindPage> createState() => _FamilyBindPageState();
}

class _FamilyBindPageState extends State<FamilyBindPage> {
  final _bindCodeController = TextEditingController();
  String? _generatedCode;

  void _generateCode() {
    final random = Random();
    final code = List.generate(6, (_) => random.nextInt(10)).join();
    setState(() => _generatedCode = code);
  }

  void _submitBindCode() {
    final code = _bindCodeController.text.trim();
    if (code.length != 6 || int.tryParse(code) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入有效的6位数字绑定码')),
      );
      return;
    }

    context.read<AppProvider>().setBindingCode(code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('绑定成功！绑定码: $code')),
    );
  }

  @override
  void dispose() {
    _bindCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final theme = Theme.of(context);
    final isElder = appProvider.isElder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('家庭绑定'),
        backgroundColor: Colors.green.shade50,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Icon(Icons.family_restroom,
                size: 64,
                color: theme.colorScheme.primary.withAlpha(77)),
            const SizedBox(height: 16),
            Text('家庭绑定',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              isElder ? '生成绑定码，让子女扫码绑定' : '输入长辈的绑定码完成绑定',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            if (appProvider.bindingCode != null)
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('已绑定',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                )),
                            Text('绑定码: ${appProvider.bindingCode}',
                                style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              if (isElder) ...[
                // 长辈端：生成绑定码
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(Icons.qr_code, size: 48, color: Colors.green),
                        const SizedBox(height: 12),
                        Text('生成绑定码',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('点击下方按钮生成6位数字绑定码，分享给子女',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 20),
                        if (_generatedCode != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 16),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: theme.colorScheme.primary),
                            ),
                            child: Text(
                              _generatedCode!,
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 8,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () {
                              context
                                  .read<AppProvider>()
                                  .setBindingCode(_generatedCode);
                            },
                            icon: const Icon(Icons.check),
                            label: const Text('确认绑定'),
                          ),
                        ] else
                          FilledButton.icon(
                            onPressed: _generateCode,
                            icon: const Icon(Icons.refresh),
                            label: const Text('生成绑定码'),
                          ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                // 子女端：输入绑定码
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(Icons.input, size: 48, color: Colors.green),
                        const SizedBox(height: 12),
                        Text('输入绑定码',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('请输入长辈分享的6位数字绑定码',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _bindCodeController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            letterSpacing: 8,
                          ),
                          decoration: const InputDecoration(
                            hintText: '000000',
                            border: OutlineInputBorder(),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _submitBindCode,
                          icon: const Icon(Icons.link),
                          label: const Text('绑定'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
