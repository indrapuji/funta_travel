import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:funta/repositories/destination_repository.dart';
import 'package:funta/screens/explore_destinations_screen.dart';
import 'package:funta/services/active_trip_progress_service.dart';
import 'package:funta/services/local_cache_service.dart';
import 'package:funta/widgets/itinerary_share_sheet.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    FuntaLocalCacheService.instance.setPreferencesForTest(prefs);
    ActiveTripProgressService.instance.resetForTest();
  });

  tearDown(() {
    ActiveTripProgressService.instance.resetForTest();
    FuntaLocalCacheService.instance.setPreferencesForTest(null);
  });

  group('ItineraryShareSheet WhatsApp estimated cost breakdown', () {
    testWidgets('includes ticket, transport, per-day, and total estimated costs',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () {
                    showItineraryShareSheet(
                      context,
                      tripName: 'Jakarta 2-Day Loop',
                      hotel: 'Thamrin Skyline Hotel, Jakarta',
                      transport: 'Public Transportation',
                      isMulti: true,
                      totalDistanceLabel: '28.5 km',
                      estimatedTicketsIdr: 55000,
                      estimatedTransportIdr: 20000,
                      departureTime: '08:00',
                      returnTime: '19:30',
                      days: const [
                        ShareItineraryDay(
                          dayNumber: 1,
                          theme: 'Heritage & Landmark',
                          distLabel: '14.0 km',
                          estimatedTicketsIdr: 25000,
                          estimatedTransportIdr: 10000,
                          stops: [
                            ShareItineraryStop(
                              name: 'Monumen Nasional',
                              area: 'Gambir',
                              timeRange: '08:20 – 10:20',
                              costLabel: 'Rp 25.000',
                            ),
                            ShareItineraryStop(
                              name: 'Masjid Istiqlal',
                              area: 'Sawah Besar',
                              timeRange: '10:35 – 11:45',
                              costLabel: 'Free',
                            ),
                          ],
                        ),
                        ShareItineraryDay(
                          dayNumber: 2,
                          theme: 'Waterfront & Art',
                          distLabel: '14.5 km',
                          estimatedTicketsIdr: 30000,
                          estimatedTransportIdr: 10000,
                          stops: [
                            ShareItineraryStop(
                              name: 'Museum MACAN',
                              area: 'Kebon Jeruk',
                              timeRange: '09:00 – 11:30',
                              costLabel: 'Rp 30.000',
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                  child: const Text('Open Share'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Share'));
      await tester.pumpAndSettle();

      expect(find.text('Bagikan Itinerary'), findsOneWidget);
      expect(find.text('WhatsApp'), findsOneWidget);

      final previewFinder = find.byType(SelectableText);
      expect(previewFinder, findsOneWidget);
      final previewText = tester.widget<SelectableText>(previewFinder).data ?? '';

      expect(previewText, contains('💰 Detail Perkiraan Biaya'));
      expect(previewText, contains('Tiket masuk destinasi: Rp 55.000'));
      expect(previewText, contains('Monumen Nasional [Hari 1]: Rp 25.000'));
      expect(previewText, contains('Museum MACAN [Hari 2]: Rp 30.000'));
      expect(
        previewText,
        contains('Transportasi umum (Public Transportation): Rp 20.000'),
      );
      expect(previewText, contains('Rincian biaya per hari:'));
      expect(
        previewText,
        contains('Hari 1: Rp 35.000 (Tiket Rp 25.000 + Transport/Parkir Rp 10.000)'),
      );
      expect(previewText, contains('Total perkiraan biaya: Rp 75.000'));

      // Toggle Estimasi Biaya chip off -> cost details disappear from preview
      await tester.tap(find.text('Estimasi Biaya'));
      await tester.pumpAndSettle();

      final updatedText =
          tester.widget<SelectableText>(previewFinder).data ?? '';
      expect(updatedText, isNot(contains('💰 Detail Perkiraan Biaya')));
      expect(updatedText, isNot(contains('Total perkiraan biaya:')));
    });
  });

  group('ExploreDestinationsScreen neutral city heading', () {
    testWidgets('shows Destinations in <City> without Curated for You label',
        (tester) async {
      final repo = DestinationRepository(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'meta': {
                'total': 2,
                'page': 1,
                'limit': 9,
                'total_pages': 1,
              },
              'data': [
                {
                  'id': 'dest_jkt_1',
                  'name': 'Monumen Nasional',
                  'city': 'Jakarta',
                  'district': 'Gambir',
                  'category': 'Culture',
                  'latitude': -6.1754,
                  'longitude': 106.8272,
                  'rating': 4.8,
                  'ticket_price_idr': 15000,
                  'estimated_visit_mins': 120,
                  'open_hours': '08:00 - 16:00',
                  'description': 'Landmark of Jakarta.',
                  'image_url': '',
                },
                {
                  'id': 'dest_jkt_2',
                  'name': 'Kota Tua Jakarta',
                  'city': 'Jakarta',
                  'district': 'Tamansari',
                  'category': 'Culture',
                  'latitude': -6.1352,
                  'longitude': 106.8133,
                  'rating': 4.7,
                  'ticket_price_idr': 0,
                  'estimated_visit_mins': 150,
                  'open_hours': '08:00 - 20:00',
                  'description': 'Historic old town square.',
                  'image_url': '',
                },
              ],
            }),
            200,
          );
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ExploreDestinationsScreen(
            initialLocation: 'Jakarta, Indonesia',
            showBottomNav: false,
            isGuest: false,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Destinations in Jakarta'), findsOneWidget);
      expect(find.text('Curated for You'), findsNothing);
    });
  });
}
