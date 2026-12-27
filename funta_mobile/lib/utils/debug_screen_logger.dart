import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const Map<String, String> kScreenFileByType = <String, String>{
  'ActiveMultiDayTripScreen': 'lib/screens/active_multi_day_trip_screen.dart',
  'ActiveSingleDayTripScreen': 'lib/screens/active_single_day_trip_screen.dart',
  'AddTripScreen': 'lib/screens/add_trip_screen.dart',
  'BookmarksScreen': 'lib/screens/bookmarks_screen.dart',
  'DestinationDetailsScreen': 'lib/screens/destination_details_screen.dart',
  'DestinationReviewsScreen': 'lib/screens/destination_reviews_screen.dart',
  'EditMultiDayTripScreen': 'lib/screens/edit_multi_day_trip_screen.dart',
  'EditProfileScreen': 'lib/screens/edit_profile_screen.dart',
  'EditSingleDayTripScreen': 'lib/screens/edit_single_day_trip_screen.dart',
  'ExploreDestinationsScreen': 'lib/screens/explore_destinations_screen.dart',
  'ExploreMapScreen': 'lib/screens/explore_map_screen.dart',
  'FavoritePlacesScreen': 'lib/screens/favorite_places_screen.dart',
  'FestivalDetailsScreen': 'lib/screens/festival_details_screen.dart',
  'FestivalsEventsScreen': 'lib/screens/festivals_events_screen.dart',
  'HomeScreen': 'lib/screens/home_screen.dart',
  'LiveRouteNavigationScreen': 'lib/screens/live_route_navigation_screen.dart',
  'LoginScreen': 'lib/screens/login_screen.dart',
  'MainShellScreen': 'lib/screens/main_shell_screen.dart',
  'MultiDayChooseDestinationsScreen':
      'lib/screens/multi_day_choose_destinations_screen.dart',
  'MultiDayCreateTripScreen': 'lib/screens/multi_day_create_trip_screen.dart',
  'MultiDayItineraryResultScreen':
      'lib/screens/multi_day_itinerary_result_screen.dart',
  'MultiDayMapViewScreen': 'lib/screens/multi_day_map_view_screen.dart',
  'MultiDayOptimizeRoutesScreen':
      'lib/screens/multi_day_optimize_routes_screen.dart',
  'MultiDayOrganizeDaysScreen':
      'lib/screens/multi_day_organize_days_screen.dart',
  'MultiStopSmartRouteScreen': 'lib/screens/multi_stop_smart_route_screen.dart',
  'MyTripsScreen': 'lib/screens/my_trips_screen.dart',
  'MyTripsSection': 'lib/screens/my_trips_section.dart',
  'NotificationsScreen': 'lib/screens/notifications_screen.dart',
  'OnboardingScreen': 'lib/screens/onboarding_screen.dart',
  'PickedForYouScreen': 'lib/screens/picked_for_you_screen.dart',
  'PlanFirstTripScreen': 'lib/screens/plan_first_trip_screen.dart',
  '_LocationMapPickerModal': 'lib/screens/plan_first_trip_screen.dart',
  'ProfileScreen': 'lib/screens/profile_screen.dart',
  'RegisterScreen': 'lib/screens/register_screen.dart',
  'SingleDayChooseDestinationsScreen':
      'lib/screens/single_day_choose_destinations_screen.dart',
  'SingleDayCreateTripScreen': 'lib/screens/single_day_create_trip_screen.dart',
  'SingleDayItineraryResultScreen':
      'lib/screens/single_day_itinerary_result_screen.dart',
  'SingleDayLiveNavigationScreen':
      'lib/screens/single_day_live_navigation_screen.dart',
  'SingleDayOptimizeRouteScreen':
      'lib/screens/single_day_optimize_route_screen.dart',
  'SingleDayRouteMapScreen': 'lib/screens/single_day_route_map_screen.dart',
  'SingleDayTripCompletedScreen':
      'lib/screens/single_day_trip_completed_screen.dart',
  'SmartRoutePreviewScreen': 'lib/screens/smart_route_preview_screen.dart',
  'SplashScreen': 'lib/screens/splash_screen.dart',
  'TravelPreferencesScreen': 'lib/screens/travel_preferences_screen.dart',
  'TripCompletedScreen': 'lib/screens/trip_completed_screen.dart',
};

const Map<String, String> _kTabScreenMap = <String, String>{
  'home': 'HomeScreen',
  'explore': 'ExploreDestinationsScreen',
  'trips': 'MyTripsScreen',
  'profile': 'ProfileScreen',
};

void debugLogScreenOpen(String screenName, {String action = 'OPEN'}) {
  if (!kDebugMode) return;
  final filePath = kScreenFileByType[screenName] ?? '(unmapped screen)';
  debugPrint('[SCREEN][$action] $screenName -> $filePath');
}

void debugLogTabScreen(String tab, {String action = 'TAB'}) {
  if (!kDebugMode) return;
  final screenName = _kTabScreenMap[tab];
  if (screenName != null) {
    debugLogScreenOpen(screenName, action: action);
  }
}

class DebugScreenObserver extends NavigatorObserver {
  String? _resolveScreenName(Route<dynamic>? route) {
    if (route == null) return null;

    final routeName = route.settings.name;
    if (routeName != null && routeName.isNotEmpty && routeName != '/') {
      return routeName;
    }

    final ctx = navigator?.context ?? route.navigator?.context;
    if (ctx != null) {
      if (route is MaterialPageRoute) {
        try {
          return route.builder(ctx).runtimeType.toString();
        } catch (_) {}
      } else if (route is PageRouteBuilder) {
        try {
          return route
              .pageBuilder(
                ctx,
                kAlwaysCompleteAnimation,
                kAlwaysDismissedAnimation,
              )
              .runtimeType
              .toString();
        } catch (_) {}
      }
    }

    if (routeName == '/') return 'SplashScreen';
    return routeName;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (!kDebugMode || route is! PageRoute) return;
    final screenName = _resolveScreenName(route);
    if (screenName != null) {
      debugLogScreenOpen(screenName, action: 'OPEN');
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (!kDebugMode || newRoute is! PageRoute) return;
    final screenName = _resolveScreenName(newRoute);
    if (screenName != null) {
      debugLogScreenOpen(screenName, action: 'REPLACE');
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (!kDebugMode || route is! PageRoute || previousRoute is! PageRoute) {
      return;
    }
    final screenName = _resolveScreenName(previousRoute);
    if (screenName != null) {
      debugLogScreenOpen(screenName, action: 'BACK');
    }
  }
}
