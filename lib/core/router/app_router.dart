import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/catalog/domain/game.dart';
import '../../features/catalog/presentation/game_detail_screen.dart';
import '../../features/catalog/presentation/search_screen.dart';
import '../../features/feedback/presentation/feedback_screen.dart';
import '../../features/lists/presentation/library_screen.dart';
import '../../features/lists/presentation/list_detail_screen.dart';
import '../../features/moderation/presentation/blocked_users_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/public_profile_screen.dart';
import '../../features/settings/presentation/privacy_policy_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.library,
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.library,
                builder: (BuildContext context, GoRouterState state) =>
                    const LibraryScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.listDetailSegment,
                    builder: (BuildContext context, GoRouterState state) {
                      final listId = state.pathParameters['listId'] ?? '';
                      return ListDetailScreen(listId: listId);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.search,
                builder: (BuildContext context, GoRouterState state) =>
                    const SearchScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.gameDetailSegment,
                    builder: (BuildContext context, GoRouterState state) {
                      final igdbId =
                          int.tryParse(state.pathParameters['igdbId'] ?? '') ??
                          0;
                      final extra = state.extra;
                      final initialGame = extra is Game ? extra : null;
                      return GameDetailScreen(
                        igdbId: igdbId,
                        initialGame: initialGame,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.profile,
                builder: (BuildContext context, GoRouterState state) =>
                    const ProfileScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.editProfileSegment,
                    builder: (BuildContext context, GoRouterState state) =>
                        const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: AppRoutes.settingsSegment,
                    builder: (BuildContext context, GoRouterState state) =>
                        const SettingsScreen(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: AppRoutes.blockedUsersSegment,
                        builder: (BuildContext context, GoRouterState state) =>
                            const BlockedUsersScreen(),
                      ),
                      GoRoute(
                        path: AppRoutes.feedbackSegment,
                        builder: (BuildContext context, GoRouterState state) =>
                            const FeedbackScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.publicProfilePattern,
        builder: (BuildContext context, GoRouterState state) {
          final userId = state.pathParameters['userId'] ?? '';
          return PublicProfileScreen(userId: userId);
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (BuildContext context, GoRouterState state) =>
            const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (BuildContext context, GoRouterState state) =>
            const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacyPolicy,
        builder: (BuildContext context, GoRouterState state) =>
            const PrivacyPolicyScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
