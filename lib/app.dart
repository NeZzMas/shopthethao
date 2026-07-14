import 'package:flutter/material.dart';

import 'repositories/firebase_auth_repository.dart';
import 'screens/login_screen.dart';
import 'screens/main_layout.dart';
import 'viewmodels/auth_view_model.dart';

class SportShopApp extends StatefulWidget {
  const SportShopApp({super.key});

  @override
  State<SportShopApp> createState() {
    return _SportShopAppState();
  }
}

class _SportShopAppState extends State<SportShopApp> {
  late final AuthViewModel _authViewModel;

  @override
  void initState() {
    super.initState();

    _authViewModel = AuthViewModel(
      FirebaseAuthRepository(),
    );
  }

  @override
  void dispose() {
    _authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sport Shop',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: _authViewModel,
        builder: (context, child) {
          final user = _authViewModel.currentUser;

          if (_authViewModel.isLoggedIn &&
              user != null) {
            return MainLayout(
              user: user,
              authViewModel: _authViewModel,
              onLogout: _authViewModel.logout,
            );
          }

          return LoginScreen(
            viewModel: _authViewModel,
          );
        },
      ),
    );
  }
}