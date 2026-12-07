import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/sistem/komponen_umum.dart';
import 'package:laundryflow_mobile/sistem/sqlite_service.dart';
import 'package:laundryflow_mobile/sistem/tema_aplikasi.dart';
import 'package:laundryflow_mobile/ubah_disini/layar_login.dart';
import 'package:laundryflow_mobile/ubah_disini/logika_aplikasi.dart';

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
