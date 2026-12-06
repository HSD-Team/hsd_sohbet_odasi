import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_bloc.dart';

/// Giriş ekranı.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthBloc>().add(
      AuthSignInRequested(email: _email.text.trim(), password: _password.text),
    );
  }

  // TODO(S2) · Orta: Giriş ve kayıt ekranı
  // Ne yapacaksınız: Şu an yalnızca giriş var; alanlar kontrol edilmiyor, hata kırmızı bir
  //   yazı olarak kalıyor. Ekranı tamamlayın.
  // Adımlar:
  //   1) Alanları bir Form'a alın: final _formKey = GlobalKey<FormState>();
  //      TextField'ları TextFormField yapın ve validator ekleyin:
  //        E-posta boşsa 'E-posta gerekli', içinde @ yoksa 'Geçerli bir e-posta yazın'
  //        Şifre 6 karakterden kısaysa 'Şifre en az 6 karakter olmalı'
  //      _submit'in başında: if (!_formKey.currentState!.validate()) return;
  //   2) Kayıt modu: bool _isRegister = false; Butonun altına bir TextButton koyun:
  //        'Hesabın yok mu? Kayıt ol'  ↔  'Zaten hesabın var mı? Giriş yap'
  //      Kayıt modunda e-postanın üstünde 'Ad' alanı çıksın (boşsa 'Ad gerekli'), ana
  //      buton 'Kayıt ol' yazsın ve AuthRegisterRequested göndersin.
  //   3) Yükleniyor: state AuthSignedOut ve isSubmitting true iken butonu kapatın
  //      (onPressed: null) ve içinde küçük bir CircularProgressIndicator gösterin.
  //   4) Hata: en alttaki kırmızı yazıyı silin. Sayfayı BlocListener<AuthBloc, AuthState> ile
  //      sarın; state AuthSignedOut ve error dolu olunca SnackBar gösterin:
  //        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  //   Etiketler aynı kalsın: 'E-posta', 'Şifre', 'Giriş yap'. Testler bunlarla arar.
  // Bitti mi?: test/login_page_test.dart → S2 testleri skip'siz geçer.
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final error = state is AuthSignedOut ? state.error : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Kulüp Sohbet Odası')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'E-posta'),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            decoration: const InputDecoration(labelText: 'Şifre'),
            obscureText: true,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _submit, child: const Text('Giriş yap')),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
