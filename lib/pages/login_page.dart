import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _otpFocusNode = FocusNode();

  bool _isOtpSent = false;
  int _countdown = 0;
  Timer? _countdownTimer;
  String? _emailError;
  String? _otpError;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _emailFocusNode.dispose();
    _otpFocusNode.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  /// 验证邮箱格式
  bool _validateEmail() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _emailError = '请输入邮箱地址';
      return false;
    }
    if (!RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email)) {
      _emailError = '请输入有效的邮箱地址';
      return false;
    }
    _emailError = null;
    return true;
  }

  /// 发送验证码
  Future<void> _sendOtp() async {
    if (!_validateEmail()) {
      setState(() {});
      return;
    }

    final email = _emailController.text.trim();
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.sendOtp(email);

    if (success && mounted) {
      setState(() {
        _isOtpSent = true;
        _countdown = 60;
        _emailError = null;
      });
      _startCountdown();
      _otpFocusNode.requestFocus();
    } else if (mounted) {
      setState(() {
        _emailError = authProvider.error ?? '发送失败';
      });
    }
  }

  /// 开始倒计时
  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  /// 验证验证码并登录
  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty || otp.length < 6) {
      setState(() => _otpError = '请输入6位验证码');
      return;
    }

    final email = _emailController.text.trim();
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.verifyOtp(email, otp);

    if (!success && mounted) {
      setState(() {
        _otpError = authProvider.error ?? '验证失败';
      });
    }
  }

  /// 重新发送验证码
  Future<void> _resendOtp() async {
    if (_countdown > 0) return;
    await _sendOtp();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo 和标题
                Icon(
                  Icons.spa,
                  size: 80,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  '颐养知行',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '守护长辈健康，关爱每时每刻',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 48),

                // 邮箱输入区域
                _buildEmailSection(theme),

                // 验证码输入区域（发送验证码后显示）
                if (_isOtpSent) ...[
                  const SizedBox(height: 20),
                  _buildOtpSection(theme),
                ],

                const SizedBox(height: 24),

                // 登录按钮
                _buildActionButton(theme, authProvider),

                const SizedBox(height: 32),

                // 底部说明
                Text(
                  '登录即表示同意《用户服务协议》和《隐私政策》',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '邮箱地址',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          focusNode: _emailFocusNode,
          keyboardType: TextInputType.emailAddress,
          enabled: !_isOtpSent,
          decoration: InputDecoration(
            hintText: '请输入邮箱地址',
            prefixIcon: const Icon(Icons.email_outlined),
            errorText: _emailError,
            counterText: '',
            filled: true,
            fillColor: _isOtpSent
                ? theme.colorScheme.surfaceContainerHighest
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            suffixIcon: _isOtpSent
                ? IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      setState(() {
                        _isOtpSent = false;
                        _countdownTimer?.cancel();
                        _countdown = 0;
                        _otpController.clear();
                        _otpError = null;
                      });
                      _emailFocusNode.requestFocus();
                    },
                    tooltip: '修改邮箱',
                  )
                : null,
          ),
          onChanged: (_) {
            if (_emailError != null) {
              setState(() => _emailError = null);
            }
          },
          onSubmitted: (_) {
            if (!_isOtpSent) {
              _sendOtp();
            }
          },
        ),
      ],
    );
  }

  Widget _buildOtpSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '验证码',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _countdown > 0 ? null : _resendOtp,
              child: Text(
                _countdown > 0 ? '${_countdown}s 后重发' : '重新获取',
                style: TextStyle(
                  color: _countdown > 0
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _otpController,
          focusNode: _otpFocusNode,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
            hintText: '请输入6位验证码',
            prefixIcon: const Icon(Icons.lock_outline),
            errorText: _otpError,
            counterText: '',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onChanged: (_) {
            if (_otpError != null) {
              setState(() => _otpError = null);
            }
          },
          onSubmitted: (_) => _verifyOtp(),
        ),
      ],
    );
  }

  Widget _buildActionButton(ThemeData theme, AuthProvider authProvider) {
    if (!_isOtpSent) {
      return FilledButton(
        onPressed: authProvider.isLoading ? null : _sendOtp,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: authProvider.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                '获取验证码',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      );
    } else {
      return FilledButton(
        onPressed: authProvider.isLoading ? null : _verifyOtp,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: authProvider.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                '登录',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      );
    }
  }
}
