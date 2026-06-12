import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/youth/youth_list_screen.dart';
import '../../features/youth/youth_detail_screen.dart';
import '../../features/plans/plan_list_screen.dart';
import '../../features/plans/plan_form_screen.dart';
import '../../features/plans/plan_detail_screen.dart';
import '../../features/meetings/meeting_list_screen.dart';
import '../../features/meetings/meeting_form_screen.dart';
import '../../features/meetings/meeting_edit_screen.dart';
import '../../features/meetings/meeting_attendance_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/change_password_screen.dart';
import '../../features/profile/preferences_screen.dart';
import '../../features/profile/notifications_screen.dart';
import '../../features/profile/sessions_screen.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../core/l10n/app_strings.dart';
import 'shell_key.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

// GoRouter bir marta yaratiladi — auth o'zgarganda faqat redirect qayta ishga tushadi
class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final auth = _ref.read(authProvider);
    if (auth.isRestoring) return null;
    final isLoggedIn = auth.isAuthenticated;
    final isSplash = state.matchedLocation == '/splash';
    final isLoggingIn = state.matchedLocation == '/login';
    if (isSplash) return null;
    if (!isLoggedIn && !isLoggingIn) return '/login';
    if (isLoggedIn && isLoggingIn) return '/home';
    return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => _HomeShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const DashboardScreen(),
          ),

          // ── Youth ────────────────────────────────────────────────────────
          GoRoute(
            path: '/home/youth',
            builder: (_, __) => const YouthListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    YouthDetailScreen(youthId: state.pathParameters['id']!),
              ),
            ],
          ),

          // ── Plans ────────────────────────────────────────────────────────
          GoRoute(
            path: '/home/plans',
            builder: (_, __) => const PlanListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, __) => const PlanFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    PlanDetailScreen(planId: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, state) => PlanFormScreen(
                        planId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),

          // ── Meetings ─────────────────────────────────────────────────────
          GoRoute(
            path: '/home/meetings',
            builder: (_, __) => const MeetingListScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, __) => const MeetingFormScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (_, state) => _MeetingDetailProxy(
                    meetingId: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, state) => MeetingEditScreen(
                        meetingId: state.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'attendance',
                    builder: (_, state) => MeetingAttendanceScreen(
                        meetingId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),

          // ── Profile ──────────────────────────────────────────────────────
          GoRoute(
            path: '/home/profile',
            builder: (_, __) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, __) => const EditProfileScreen(),
              ),
              GoRoute(
                path: 'password',
                builder: (_, __) => const ChangePasswordScreen(),
              ),
              GoRoute(
                path: 'preferences',
                builder: (_, __) => const PreferencesScreen(),
              ),
              GoRoute(
                path: 'notifications',
                builder: (_, __) => const NotificationsScreen(),
              ),
              GoRoute(
                path: 'sessions',
                builder: (_, __) => const SessionsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

/// Meeting list dan tap bo'lganda attendance ekraniga yo'naltiradi.
class _MeetingDetailProxy extends StatelessWidget {
  final String meetingId;
  const _MeetingDetailProxy({required this.meetingId});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.replace('/home/meetings/$meetingId/attendance');
    });
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _HomeShell extends ConsumerStatefulWidget {
  final Widget child;
  const _HomeShell({required this.child});

  @override
  ConsumerState<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<_HomeShell> {
  int _currentIndex = 0;

  static const _tabs = [
    '/home',
    '/home/youth',
    '/home/meetings',
    '/home/profile',
  ];

  void _onTap(int index) {
    setState(() => _currentIndex = index);
    context.go(_tabs[index]);
  }

  int _matchTabIndex(String location) {
    if (location == '/home') return 0;
    for (int i = 1; i < _tabs.length; i++) {
      if (location == _tabs[i] ||
          location.startsWith('${_tabs[i]}/')) {
        return i;
      }
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);
    final location = GoRouterState.of(context).matchedLocation;

    final rawIdx = _matchTabIndex(location);
    if (rawIdx >= 0 && rawIdx != _currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _currentIndex = rawIdx);
      });
    }

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
          context.go('/home');
        }
      },
      child: Scaffold(
        key: shellScaffoldKey,
        endDrawer: const AppDrawer(),
        body: widget.child,
        bottomNavigationBar: BottomNavigationBar(
                currentIndex: _currentIndex.clamp(0, 3),
                onTap: _onTap,
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.home_outlined),
                    activeIcon: const Icon(Icons.home),
                    label: l10n.navHome,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.people_outline),
                    activeIcon: const Icon(Icons.people),
                    label: l10n.navYouth,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.calendar_today_outlined),
                    activeIcon: const Icon(Icons.calendar_today),
                    label: l10n.navMeetings,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.person_outline),
                    activeIcon: const Icon(Icons.person),
                    label: l10n.navProfile,
                  ),
                ],
              ),
      ),
    );
  }
}
