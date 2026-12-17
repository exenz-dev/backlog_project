abstract final class AppRoutes {
  static const String library = '/library';
  static const String listDetailSegment = 'list/:listId';
  static String listDetail(String listId) => '$library/list/$listId';
  static const String search = '/search';
  static const String gameDetailSegment = 'game/:igdbId';
  static String gameDetail(int igdbId) => '$search/game/$igdbId';
  static const String profile = '/profile';
  static const String editProfileSegment = 'edit';
  static const String editProfile = '$profile/$editProfileSegment';
  static const String settingsSegment = 'settings';
  static const String settings = '$profile/$settingsSegment';
  static const String blockedUsersSegment = 'blocked-users';
  static const String blockedUsers = '$settings/$blockedUsersSegment';
  static const String feedbackSegment = 'feedback';
  static const String feedback = '$settings/$feedbackSegment';
  static const String publicProfilePattern = '/user/:userId';
  static String publicProfile(String userId) => '/user/$userId';

  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String privacyPolicy = '/privacy-policy';
}
