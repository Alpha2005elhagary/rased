import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'data/repositories/prediction_repository.dart';
import 'presentation/viewmodels/home_viewmodel.dart';
import 'presentation/viewmodels/history_viewmodel.dart';
import 'presentation/viewmodels/settings_viewmodel.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';
import 'core/deep_link_handler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RasedApp());
}

class RasedApp extends StatelessWidget {
  const RasedApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = PredictionRepository();
    final settings = SettingsViewModel();
    final auth = AuthViewModel();
    final router = AppRouter.create(auth);
    return MultiProvider(
      providers: [
        Provider<PredictionRepository>.value(value: repo),
        ChangeNotifierProvider<SettingsViewModel>.value(value: settings),
        ChangeNotifierProvider<HomeViewModel>(create: (_) => HomeViewModel(repo)),
        ChangeNotifierProvider<HistoryViewModel>(create: (_) => HistoryViewModel(repo)),
        ChangeNotifierProvider<AuthViewModel>.value(value: auth),
      ],
      child: Consumer<SettingsViewModel>(
        builder: (_, s, __) => MaterialApp.router(
          title: 'راصد',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
          routerConfig: router,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: DeepLinkHandler(router: router, child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}
