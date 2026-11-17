import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drone/core/services/auth_repository.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  
  // İHA Pilot Bilgileri
  final _shgmController = TextEditingController();
  final _licenseTypeController = TextEditingController();
  final _licenseNoController = TextEditingController();

  bool _agreeTerms = false;
  bool _isLoading = false;
  String? _errorMessage;
  int _passwordStrength = 0; // 0: Boş, 1: Zayıf, 2: Orta, 3: İyi, 4: Güçlü

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updatePasswordStrength);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_updatePasswordStrength);
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _shgmController.dispose();
    _licenseTypeController.dispose();
    _licenseNoController.dispose();
    super.dispose();
  }

  void _updatePasswordStrength() {
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _passwordStrength = 0);
      return;
    }
    
    int strength = 0;
    if (password.length >= 6) strength += 1;
    if (password.length >= 8) strength += 1;
    if (RegExp(r'[A-Z]').hasMatch(password) && RegExp(r'[a-z]').hasMatch(password)) strength += 1;
    if (RegExp(r'[0-9!@#\$&*~]').hasMatch(password)) strength += 1;
    
    setState(() {
      _passwordStrength = strength == 0 ? 1 : strength;
    });
  }

  Color _getStrengthColor() {
    switch (_passwordStrength) {
      case 1: return AppColors.danger;
      case 2: return Colors.orange;
      case 3: return Colors.yellow;
      case 4: return AppColors.success;
      default: return AppColors.mutedText;
    }
  }

  String _getStrengthText() {
    switch (_passwordStrength) {
      case 1: return 'Zayıf';
      case 2: return 'Orta';
      case 3: return 'İyi';
      case 4: return 'Güçlü';
      default: return 'Şifre Girin';
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeTerms) {
      setState(() => _errorMessage = 'Kullanım koşullarını onaylamalısınız.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        shgmNo: _shgmController.text.trim(),
        licenseType: _licenseTypeController.text.trim(),
        licenseNo: _licenseNoController.text.trim(),
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kayıt başarılı! Lütfen giriş yapın.'),
            backgroundColor: AppColors.success,
          ),
        );
        // Otomatik Giriş ekranına atar
        context.pushReplacement('/login');
      }
    } on AuthException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = 'Beklenmeyen bir hata oluştu.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Kayıt Ol', style: TextStyle(color: AppColors.primaryText)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryText),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.danger.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppColors.danger),
                    textAlign: TextAlign.center,
                  ),
                ),
                
              _buildTextField(_nameController, 'Ad Soyad*', Icons.person_outline, validator: (v) => v!.isEmpty ? 'Gerekli' : null),
              const SizedBox(height: 16),
              _buildTextField(_emailController, 'E-posta*', Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: (v) => !v!.contains('@') ? 'Geçerli bir e-posta girin' : null),
              const SizedBox(height: 16),
              _buildTextField(_phoneController, 'Telefon (Opsiyonel)', Icons.phone_outlined, keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              _buildTextField(_passwordController, 'Şifre*', Icons.lock_outline, obscureText: true, validator: (v) => v!.length < 6 ? 'En az 6 karakter' : null),
              
              // Şifre Güvenlik Barı
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: List.generate(4, (index) {
                        return Expanded(
                          child: Container(
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: _passwordStrength > index ? _getStrengthColor() : AppColors.mutedText.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getStrengthText(),
                    style: TextStyle(color: _passwordStrength > 0 ? _getStrengthColor() : AppColors.mutedText, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField(_passwordConfirmController, 'Şifre Tekrar*', Icons.lock_outline, obscureText: true, validator: (v) => v != _passwordController.text ? 'Şifreler eşleşmiyor' : null),
              
              const SizedBox(height: 24),
              const Text('İHA Pilot Bilgileri', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              _buildTextField(_shgmController, 'SHGM Kayıt Numarası*', Icons.assignment_outlined, validator: (v) => v!.isEmpty ? 'Gerekli' : null),
              const SizedBox(height: 16),
              _buildTextField(_licenseTypeController, 'Lisans Türü (Ticari/Sportif)*', Icons.badge_outlined, validator: (v) => v!.isEmpty ? 'Gerekli' : null),
              const SizedBox(height: 16),
              _buildTextField(_licenseNoController, 'Lisans Numarası*', Icons.card_membership, validator: (v) => v!.isEmpty ? 'Gerekli' : null),
              
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _agreeTerms,
                    onChanged: (v) => setState(() => _agreeTerms = v ?? false),
                    activeColor: AppColors.primaryAccent,
                  ),
                  const Expanded(
                    child: Text('Kullanım Koşulları ve Gizlilik Politikasını okudum ve kabul ediyorum.', 
                      style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleRegister,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.primaryAccent,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isLoading 
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.background, strokeWidth: 2))
                    : const Text('KAYIT OL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Zaten hesabınız var mı?', style: TextStyle(color: AppColors.secondaryText)),
                  TextButton(
                    onPressed: () => context.pushReplacement('/login'),
                    child: const Text('Giriş Yap', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscureText = false, TextInputType? keyboardType, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.primaryText),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        prefixIcon: Icon(icon, color: AppColors.mutedText),
        errorStyle: const TextStyle(color: AppColors.danger),
      ),
    );
  }
}
