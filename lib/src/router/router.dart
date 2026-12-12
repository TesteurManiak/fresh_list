import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/src/features/home/navigation/home_route.dart'
    as home;
import 'package:fresh_list/src/features/home/widgets/shared_text_listener.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider.family<GoRouter, bool>((
  ref,
  debugLogDiagnostics,
) {
  return GoRouter(
    routes: [
      ShellRoute(
        builder: (_, _, child) => SharedTextListener(child: child),
        routes: [...home.$appRoutes],
      ),
    ],
    debugLogDiagnostics: debugLogDiagnostics,
  );
});
