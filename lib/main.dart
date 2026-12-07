import 'package:flutter/material.dart';

import 'data/repositories/laundry_repository.dart';
import 'data/services/database_service.dart';
import 'ui/core/responsive_shell.dart';
import 'ui/core/syaqil_tokens.dart';
import 'ui/features/auth/view_models/login_view_model.dart';
import 'ui/features/auth/views/login_view.dart';
import 'ui/features/orders/view_models/orders_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = LaundryRepository(database: SqliteDatabaseService());
  runApp(LaundryFlowApp(repository: repository));
}

class LaundryFlowApp extends StatefulWidget {
  const LaundryFlowApp({
    super.key,
    required this.repository,
    this.enablePrefs = true,
  });

  final LaundryRepository repository;
  final bool enablePrefs;

  @override
  State<LaundryFlowApp> createState() => _LaundryFlowAppState();
}

class _LaundryFlowAppState extends State<LaundryFlowApp> {
  late final LoginViewModel _loginViewModel;
  late final OrdersViewModel _ordersViewModel;

  @override
  void initState() {
    super.initState();
    _loginViewModel = LoginViewModel(
      repository: widget.repository,
      enablePrefs: widget.enablePrefs,
    );
    _ordersViewModel = OrdersViewModel(repository: widget.repository);
  }

  @override
  void dispose() {
    _loginViewModel.dispose();
    _ordersViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaundryFlow — Syaqil Laundry',
      debugShowCheckedModeBanner: false,
      theme: SyaqilTokens.buildTheme(),
      home: ListenableBuilder(
        listenable: _loginViewModel,
        builder: (context, _) {
          final user = _loginViewModel.currentUser;
          if (user == null) {
            return LoginView(viewModel: _loginViewModel);
          }
          return ResponsiveHomeShell(
            user: user,
            ordersViewModel: _ordersViewModel,
            onLogout: _loginViewModel.logout,
          );
        },
      ),
    );
  }
}
