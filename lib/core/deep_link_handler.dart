import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../presentation/viewmodels/auth_viewmodel.dart';

class DeepLinkHandler extends StatefulWidget {
  final GoRouter router;
  final Widget child;
  const DeepLinkHandler({super.key, required this.router, required this.child});

  @override
  State<DeepLinkHandler> createState() => _DeepLinkHandlerState();
}

class _DeepLinkHandlerState extends State<DeepLinkHandler> {
  final _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    _appLinks.uriLinkStream.listen(_handle);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _appLinks.getInitialLink().then((uri) {
        if (uri != null) _handle(uri);
      });
    });
  }

  Future<void> _handle(Uri uri) async {
    final isRased = uri.scheme == 'rased' && uri.host == 'auth';
    final isCallback = uri.scheme.startsWith('appwrite-callback-');
    if (!isRased && !isCallback) return;
    final auth = context.read<AuthViewModel>();
    final ok = await auth.handleOAuthCallback(uri);
    if (ok && mounted) {
      widget.router.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
