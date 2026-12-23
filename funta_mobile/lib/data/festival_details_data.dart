import 'festivals_data.dart';

class FuntaFestivalScheduleItem {
  final String time;
  final String title;
  final String description;

  const FuntaFestivalScheduleItem({
    required this.time,
    required this.title,
    required this.description,
  });
}

class FuntaFestivalScheduleDay {
  final String id;
  final String tabLabel;
  final List<FuntaFestivalScheduleItem> items;

  const FuntaFestivalScheduleDay({
    required this.id,
    required this.tabLabel,
    required this.items,
  });
}

class FuntaFestivalHighlight {
  final String iconKey;
  final String label;

  const FuntaFestivalHighlight({
    required this.iconKey,
    required this.label,
  });
}

class FuntaFestivalVisitorTip {
  final String title;
  final String badge;
  final String body;

  const FuntaFestivalVisitorTip({
    required this.title,
    required this.badge,
    required this.body,
  });
}

class FuntaFestivalDetailContent {
  final String heroBadge;
  final String heroDateLabel;
  final String categoryLabel;
  final String fullAddress;
  final String shortDates;
  final String hours;
  final String admission;
  final String about;
  final String programLabel;
  final List<FuntaFestivalScheduleDay> scheduleDays;
  final List<FuntaFestivalHighlight> highlights;
  final FuntaFestivalVisitorTip visitorTip;
  final String mapAddressLabel;
  final String bottomDateLabel;

  const FuntaFestivalDetailContent({
    required this.heroBadge,
    required this.heroDateLabel,
    required this.categoryLabel,
    required this.fullAddress,
    required this.shortDates,
    required this.hours,
    required this.admission,
    required this.about,
    required this.programLabel,
    required this.scheduleDays,
    required this.highlights,
    required this.visitorTip,
    required this.mapAddressLabel,
    required this.bottomDateLabel,
  });
}

const FuntaFestivalDetailContent _monasNewYearDetail =
    FuntaFestivalDetailContent(
  heroBadge: 'Jakarta · Featured Event',
  heroDateLabel: 'Dec 31 – Jan 2, 2027',
  categoryLabel: 'Light Festival & Cultural Night',
  fullAddress: 'Merdeka Square, Central Jakarta',
  shortDates: 'Dec 31–Jan 2',
  hours: '18:00–00:30',
  admission: 'Free Entry',
  about:
      'Celebrate the turn of the year at Jakarta’s iconic National Monument. Over three nights, the 132-meter obelisk transforms into a giant canvas for synchronized 3D projection mapping, accompanied by a Betawi culinary night market, traditional Ondel-Ondel street parades, and live indie acoustic stages across Merdeka Square.',
  programLabel: '3-Night Program',
  scheduleDays: [
    FuntaFestivalScheduleDay(
      id: 'day1',
      tabLabel: 'Dec 31 · Eve',
      items: [
        FuntaFestivalScheduleItem(
          time: '18:00',
          title: 'Betawi Culinary & Craft Night Market',
          description:
              'Kerak telor, soto Betawi & 40+ local artisan booths along South Plaza.',
        ),
        FuntaFestivalScheduleItem(
          time: '20:30',
          title: 'Monas 3D Projection Mapping Show',
          description:
              'Synchronized light & sound showcase illuminating the monument facade.',
        ),
        FuntaFestivalScheduleItem(
          time: '23:15',
          title: 'Main Stage Concert & Midnight Countdown',
          description:
              'Live Indonesian indie bands leading into the 2027 drone light finale.',
        ),
      ],
    ),
    FuntaFestivalScheduleDay(
      id: 'day2',
      tabLabel: 'Jan 1 · Day 2',
      items: [
        FuntaFestivalScheduleItem(
          time: '18:30',
          title: 'Ondel-Ondel & Tanjidor Cultural Parade',
          description:
              'Traditional Jakarta street procession around the Merdeka Square loop.',
        ),
        FuntaFestivalScheduleItem(
          time: '20:30',
          title: 'Archipelago Light Story Show',
          description:
              'Evening light projection celebrating Indonesian heritage & islands.',
        ),
      ],
    ),
    FuntaFestivalScheduleDay(
      id: 'day3',
      tabLabel: 'Jan 2 · Closing',
      items: [
        FuntaFestivalScheduleItem(
          time: '19:00',
          title: 'Acoustic Sunset & Culinary Finale',
          description:
              'Relaxed closing evening with local coffee roasters and acoustic sets.',
        ),
        FuntaFestivalScheduleItem(
          time: '21:00',
          title: 'Encore Light Projection',
          description:
              'Final encore screening on the National Monument obelisk.',
        ),
      ],
    ),
  ],
  highlights: [
    FuntaFestivalHighlight(
        iconKey: 'auto_awesome', label: '3D Light Mapping'),
    FuntaFestivalHighlight(iconKey: 'restaurant', label: 'Betawi Food Market'),
    FuntaFestivalHighlight(iconKey: 'music_note', label: 'Live Music Stage'),
    FuntaFestivalHighlight(
        iconKey: 'directions_bus', label: 'TransJakarta Access'),
  ],
  visitorTip: FuntaFestivalVisitorTip(
    title: 'Best Viewing & Transit',
    badge: 'Arrive by 19:00',
    body:
        'Jalan Medan Merdeka closes to private cars at 18:00. Take TransJakarta Corridor 1 to Monas Halt and head to the North Lawn for unobstructed projection views.',
  ),
  mapAddressLabel: 'Merdeka Square · Gambir, Central Jakarta',
  bottomDateLabel: 'Dec 31 – Jan 2',
);

String _inferCategory(String title, String summary) {
  final text = '$title $summary'.toLowerCase();
  if (text.contains('jazz') ||
      text.contains('acoustic') ||
      text.contains('music')) {
    return 'Music & Cultural Showcase';
  }
  if (text.contains('food') ||
      text.contains('culinary') ||
      text.contains('market')) {
    return 'Culinary & Night Market';
  }
  if (text.contains('kite') ||
      text.contains('coastal') ||
      text.contains('beach')) {
    return 'Coastal & Outdoor Festival';
  }
  if (text.contains('light') || text.contains('lantern')) {
    return 'Light Festival & Cultural Night';
  }
  if (text.contains('art') ||
      text.contains('craft') ||
      text.contains('mask') ||
      text.contains('batik')) {
    return 'Arts & Heritage Exhibition';
  }
  return 'Cultural Festival & Parade';
}

FuntaFestivalVisitorTip _inferVisitorTip(String city, String venue) {
  switch (city) {
    case 'Jakarta':
      return FuntaFestivalVisitorTip(
        title: 'Best Viewing & Transit',
        badge: 'Use Transit',
        body:
            'Traffic around $venue builds up quickly on festival evenings. Use TransJakarta or MRT nearby and arrive at least 45 minutes before the main stage starts.',
      );
    case 'Yogyakarta':
      return FuntaFestivalVisitorTip(
        title: 'Arrival & Local Tip',
        badge: 'Arrive Early',
        body:
            'Parking near $venue fills up before dusk. Consider staying within central Yogyakarta and taking a short ride-share or becak to avoid road closures.',
      );
    case 'Bandung':
      return FuntaFestivalVisitorTip(
        title: 'Weather & Transit Tip',
        badge: 'Bring a Jacket',
        body:
            'Evenings around $venue can turn cool and breezy. Layer up, pack a compact raincoat, and allow extra travel time for weekend highland traffic.',
      );
    case 'Surabaya':
      return FuntaFestivalVisitorTip(
        title: 'Best Viewing & Access',
        badge: 'Arrive by 18:00',
        body:
            'The promenade around $venue lights up just after sunset. Arrive early for waterfront seating and comfortable pedestrian access during peak hours.',
      );
    default:
      return FuntaFestivalVisitorTip(
        title: 'Local Etiquette & Tip',
        badge: 'Arrive Early',
        body:
            'Plan to reach $venue before peak evening crowds. Bring cashless payment options for craft booths, light refreshments, and local shuttle tickets.',
      );
  }
}

String _shortDateFromLabel(String dateLabel) {
  return dateLabel.replaceAll(', 2027', '').replaceAll(', 2026', '').trim();
}

FuntaFestivalDetailContent getFuntaFestivalDetail(FuntaFestivalItem festival) {
  if (festival.id == 'fest_jkt_new_year') {
    return _monasNewYearDetail;
  }

  final lowerTitle = festival.title.toLowerCase();
  final isMorningOrDay = lowerTitle.contains('dawn') ||
      lowerTitle.contains('kite') ||
      lowerTitle.contains('tour') ||
      lowerTitle.contains('outlet');

  final hours = isMorningOrDay ? '09:00–18:00' : '16:30–22:30';
  final admission = lowerTitle.contains('jazz') ||
          lowerTitle.contains('arts') ||
          lowerTitle.contains('expo')
      ? 'From Rp 35k'
      : 'Free Entry';

  final shortDates = _shortDateFromLabel(festival.dateLabel);
  final firstDayToken = shortDates.split('–').first.trim();
  final summaryTrimmed = festival.summary.endsWith('.')
      ? festival.summary.substring(0, festival.summary.length - 1)
      : festival.summary;
  final lowerSummary = summaryTrimmed.isNotEmpty
      ? '${summaryTrimmed[0].toLowerCase()}${summaryTrimmed.substring(1)}'
      : summaryTrimmed;
  final heroDateLabel = festival.dateLabel.contains('2027')
      ? festival.dateLabel
      : '${festival.dateLabel}, 2027';

  return FuntaFestivalDetailContent(
    heroBadge:
        '${festival.city} · ${festival.isFeatured ? 'Featured Event' : 'Festival'}',
    heroDateLabel: heroDateLabel,
    categoryLabel: _inferCategory(festival.title, festival.summary),
    fullAddress: '${festival.venue}, ${festival.city}',
    shortDates: shortDates,
    hours: hours,
    admission: admission,
    about:
        'Experience ${festival.title} at ${festival.venue} in ${festival.city}. This seasonal celebration brings together $lowerSummary, connecting travelers and locals through vibrant performances, curated regional flavors, and memorable photo-worthy backdrops.',
    programLabel: 'Event Highlights',
    scheduleDays: [
      FuntaFestivalScheduleDay(
        id: 'day1',
        tabLabel: '$firstDayToken · Open',
        items: [
          FuntaFestivalScheduleItem(
            time: isMorningOrDay ? '09:00' : '16:30',
            title: 'Opening Market & Community Showcase',
            description:
                'Browse local artisan booths, regional snacks, and creative pop-ups across ${festival.venue}.',
          ),
          FuntaFestivalScheduleItem(
            time: isMorningOrDay ? '13:00' : '19:00',
            title: 'Signature ${festival.city} Cultural Stage',
            description: festival.summary,
          ),
          FuntaFestivalScheduleItem(
            time: isMorningOrDay ? '16:30' : '21:00',
            title: 'Evening Gathering & Photo Walk',
            description:
                'Catch golden-hour lighting, acoustic sets, and curated local food stalls before closing.',
          ),
        ],
      ),
      FuntaFestivalScheduleDay(
        id: 'day2',
        tabLabel: 'Day 2 · Main',
        items: [
          FuntaFestivalScheduleItem(
            time: isMorningOrDay ? '10:00' : '17:30',
            title: 'Workshop & Heritage Walk',
            description:
                'Guided hands-on cultural session highlighting traditions unique to ${festival.city}.',
          ),
          FuntaFestivalScheduleItem(
            time: isMorningOrDay ? '14:30' : '20:00',
            title: 'Headline Live Performance',
            description:
                'Extended main stage performance featuring regional artists and guest ensembles.',
          ),
        ],
      ),
      FuntaFestivalScheduleDay(
        id: 'day3',
        tabLabel: 'Closing Day',
        items: [
          FuntaFestivalScheduleItem(
            time: isMorningOrDay ? '11:00' : '18:00',
            title: 'Culinary Tasting & Craft Finale',
            description:
                'Final chance to sample limited-edition festival dishes and handmade souvenirs.',
          ),
          FuntaFestivalScheduleItem(
            time: isMorningOrDay ? '16:00' : '21:15',
            title: 'Closing Parade & Encore Session',
            description:
                'Celebratory wrap-up gathering at the heart of ${festival.venue}.',
          ),
        ],
      ),
    ],
    highlights: [
      const FuntaFestivalHighlight(
          iconKey: 'auto_awesome', label: 'Featured Showcase'),
      FuntaFestivalHighlight(
          iconKey: 'restaurant', label: '${festival.city} Food Stalls'),
      const FuntaFestivalHighlight(
          iconKey: 'music_note', label: 'Live Performances'),
      const FuntaFestivalHighlight(
          iconKey: 'photo_camera', label: 'Photo-Worthy Venue'),
    ],
    visitorTip: _inferVisitorTip(festival.city, festival.venue),
    mapAddressLabel: '${festival.venue} · ${festival.city}',
    bottomDateLabel: shortDates,
  );
}
