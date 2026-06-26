import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/schedule/schedule_screen.dart';
import '../screens/events/events_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/rooms/rooms_screen.dart';
import '../screens/rooms/room_reservation_screen.dart';
import '../screens/qr/qr_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/consultations/consultations_screen.dart';
import '../models/room_model.dart';
import '../widgets/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(AuthProvider authProvider) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    refreshListenable: authProvider,
    initialLocation: '/home',
    redirect: (context, state) {
      final status = authProvider.status;
      if (status == AuthStatus.unknown) return null;

      final isAuth = status == AuthStatus.authenticated;
      final isOnAuth = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isAuth && !isOnAuth) return '/login';
      if (isAuth && isOnAuth) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/schedule',
            builder: (context, state) => const ScheduleScreen(),
          ),
          GoRoute(
            path: '/events',
            builder: (context, state) => const EventsScreen(),
          ),
          GoRoute(
            path: '/consultations',
            builder: (context, state) => const ConsultationsScreen(),
          ),
          GoRoute(
            path: '/map',
            builder: (context, state) => const MapScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/rooms',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RoomsScreen(),
      ),
      GoRoute(
        path: '/room-reservation',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final room = state.extra as RoomModel;
          return RoomReservationScreen(room: room);
        },
      ),
      GoRoute(
        path: '/qr',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const QrScreen(),
      ),
    ],
  );
}
