class FuntaFestivalItem {
  final String id;
  final String title;
  final String city;
  final String venue;

  /// ISO date (YYYY-MM-DD) used for ascending chronological sorting.
  final String startDate;
  final String dateLabel;
  final String summary;
  final String imageAsset;
  final String destinationId;
  final bool isFeatured;

  const FuntaFestivalItem({
    required this.id,
    required this.title,
    required this.city,
    required this.venue,
    required this.startDate,
    required this.dateLabel,
    required this.summary,
    required this.imageAsset,
    required this.destinationId,
    this.isFeatured = false,
  });

  factory FuntaFestivalItem.fromJson(Map<String, dynamic> json) {
    return FuntaFestivalItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      venue: (json['venue'] as String?) ?? '',
      startDate: (json['start_date'] as String?) ?? '',
      dateLabel: (json['date_label'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      imageAsset: (json['image_asset'] as String?) ?? '',
      destinationId: (json['destination_id'] as String?) ?? '',
      isFeatured: json['is_featured'] == true,
    );
  }
}

const List<String> funtaFestivalCityFilters = [
  'All',
  'Jakarta',
  'Yogyakarta',
  'Bandung',
  'Surabaya',
  'Denpasar',
];

const List<FuntaFestivalItem> _unsortedFuntaFestivals = [
  // Jakarta (5)
  FuntaFestivalItem(
    id: 'fest_jkt_new_year',
    title: 'Monas New Year Light Fest',
    city: 'Jakarta',
    venue: 'Central Jakarta',
    startDate: '2026-12-31',
    dateLabel: 'Dec 31 – Jan 2',
    summary:
        'Projection mapping, Betawi culinary stalls & fireworks at Merdeka Square.',
    imageAsset: 'assets/images/dest_monas_jakarta_1797582601392.jpg',
    destinationId: 'dest_jkt_01',
    isFeatured: true,
  ),
  FuntaFestivalItem(
    id: 'fest_jkt_kota_tua',
    title: 'Kota Tua Heritage Week',
    city: 'Jakarta',
    venue: 'Fatahillah Square',
    startDate: '2027-03-14',
    dateLabel: 'Mar 14–16, 2027',
    summary:
        'Vintage bike parade, colonial architecture walks & evening jazz at Fatahillah.',
    imageAsset: 'assets/images/dest_kota_tua_jakarta_1797582604860.jpg',
    destinationId: 'dest_jkt_02',
  ),
  FuntaFestivalItem(
    id: 'fest_jkt_anniversary',
    title: 'Jakarta Anniversary Parade',
    city: 'Jakarta',
    venue: 'TMII Main Plaza',
    startDate: '2027-06-20',
    dateLabel: 'Jun 20–22, 2027',
    summary:
        'Archipelago pavilion showcase, Ondel-Ondel carnival & family cultural stage.',
    imageAsset: 'assets/images/dest_tmii_jakarta_1797642276687.jpg',
    destinationId: 'dest_jkt_04',
  ),
  FuntaFestivalItem(
    id: 'fest_jkt_ancol_coastal',
    title: 'Ancol Coastal Food & Music Fest',
    city: 'Jakarta',
    venue: 'Ancol Bayfront',
    startDate: '2027-08-22',
    dateLabel: 'Aug 22–24, 2027',
    summary:
        'Sunset acoustic stage, bayfront seafood market & beach lantern release.',
    imageAsset: 'assets/images/dest_ancol_jakarta_1797642274818.jpg',
    destinationId: 'dest_jkt_03',
  ),
  FuntaFestivalItem(
    id: 'fest_jkt_istiqlal_expo',
    title: 'Istiqlal Lantern & Craft Expo',
    city: 'Jakarta',
    venue: 'Sawah Besar Courtyard',
    startDate: '2027-10-16',
    dateLabel: 'Oct 16–18, 2027',
    summary:
        'Illuminated courtyard walk, artisan crafts & evening community culinary fair.',
    imageAsset: 'assets/images/dest_istiqlal_jakarta_1797642274470.jpg',
    destinationId: 'dest_jkt_05',
  ),

  // Yogyakarta (5)
  FuntaFestivalItem(
    id: 'fest_ygj_heritage',
    title: 'Jogja Heritage Night Fest 2027',
    city: 'Yogyakarta',
    venue: 'Borobudur Park',
    startDate: '2027-02-20',
    dateLabel: 'Feb 20–22, 2027',
    summary:
        'Gamelan parade, batik craft market & Malioboro evening lantern walk.',
    imageAsset: 'assets/images/trip_yogyakarta_borobudur_1797582605480.jpg',
    destinationId: 'dest_ygj_01',
  ),
  FuntaFestivalItem(
    id: 'fest_ygj_prambanan',
    title: 'Prambanan Jazz & Ballet Nights',
    city: 'Yogyakarta',
    venue: 'Prambanan Open Stage',
    startDate: '2027-05-08',
    dateLabel: 'May 8–10, 2027',
    summary:
        'Open-air jazz sessions & Ramayana ballet set against lit temple spires.',
    imageAsset: 'assets/images/dest_prambanan_yogya_1797642276424.jpg',
    destinationId: 'dest_ygj_02',
  ),
  FuntaFestivalItem(
    id: 'fest_ygj_taman_sari',
    title: 'Taman Sari Royal Culture Days',
    city: 'Yogyakarta',
    venue: 'Kraton District',
    startDate: '2027-07-17',
    dateLabel: 'Jul 17–19, 2027',
    summary:
        'Heritage palace walks, batik workshops & traditional Javanese tea tasting.',
    imageAsset: 'assets/images/dest_taman_sari_yogya_1797695998173.jpg',
    destinationId: 'dest_ygj_03',
  ),
  FuntaFestivalItem(
    id: 'fest_ygj_malioboro',
    title: 'Malioboro Batik & Lantern Walk',
    city: 'Yogyakarta',
    venue: 'Malioboro & Kraton',
    startDate: '2027-09-25',
    dateLabel: 'Sep 25–27, 2027',
    summary:
        'Car-free evening stroll with batik installations, angkringan & acoustic music.',
    imageAsset: 'assets/images/dest_malioboro_yogyakarta_1797841321469.jpg',
    destinationId: 'dest_ygj_04',
  ),
  FuntaFestivalItem(
    id: 'fest_ygj_parangtritis',
    title: 'Parangtritis Sunset Kite Fest',
    city: 'Yogyakarta',
    venue: 'Bantul Coastal Dunes',
    startDate: '2027-12-04',
    dateLabel: 'Dec 4–6, 2027',
    summary:
        'Giant coastal kite displays, dune photography & seaside sunset food stalls.',
    imageAsset: 'assets/images/dest_parangtritis_coastal_1797695998538.jpg',
    destinationId: 'dest_ygj_05',
  ),

  // Bandung (5)
  FuntaFestivalItem(
    id: 'fest_bdg_braga',
    title: 'Braga Art & Vinyl Weekend',
    city: 'Bandung',
    venue: 'Jalan Braga District',
    startDate: '2027-01-23',
    dateLabel: 'Jan 23–25, 2027',
    summary:
        'Street painting pop-ups, indie vinyl stalls & vintage bakery coffee crawl.',
    imageAsset: 'assets/images/dest_kuliner_nusantara_1797695997379.jpg',
    destinationId: 'dest_bdg_03',
  ),
  FuntaFestivalItem(
    id: 'fest_bdg_kawah_putih',
    title: 'Kawah Putih Mist & Acoustic Fest',
    city: 'Bandung',
    venue: 'Ciwidey Crater Lake',
    startDate: '2027-04-17',
    dateLabel: 'Apr 17–18, 2027',
    summary:
        'Morning highland folk sessions, pine forest walks & local coffee roasters.',
    imageAsset: 'assets/images/dest_kawah_putih_bandung_1797695997922.jpg',
    destinationId: 'dest_bdg_01',
  ),
  FuntaFestivalItem(
    id: 'fest_bdg_outlet_week',
    title: 'Bandung Creative Outlet Week',
    city: 'Bandung',
    venue: 'Cihampelas Promenade',
    startDate: '2027-07-03',
    dateLabel: 'Jul 3–5, 2027',
    summary:
        'Independent fashion showcase, terrace markets & evening live band sets.',
    imageAsset: 'assets/images/dest_shopping_jakarta_1797695996807.jpg',
    destinationId: 'dest_bdg_04',
  ),
  FuntaFestivalItem(
    id: 'fest_bdg_heritage',
    title: 'Gedung Sate Heritage Fest',
    city: 'Bandung',
    venue: 'Diponegoro Park',
    startDate: '2027-09-12',
    dateLabel: 'Sep 12–14, 2027',
    summary: 'Art deco night tour, acoustic stage & Sundanese culinary market.',
    imageAsset: 'assets/images/dest_gedung_sate_bandung_1797841320463.jpg',
    destinationId: 'dest_bdg_06',
  ),
  FuntaFestivalItem(
    id: 'fest_bdg_ciwidey',
    title: 'Ciwidey Highland Lantern Camp',
    city: 'Bandung',
    venue: 'Lembang Highlands',
    startDate: '2027-11-20',
    dateLabel: 'Nov 20–21, 2027',
    summary:
        'Starry highland camp, warm Sundanese street snacks & volcanic rim sunrise.',
    imageAsset: 'assets/images/dest_kawah_putih_bandung_1797695997922.jpg',
    destinationId: 'dest_bdg_05',
  ),

  // Surabaya (5)
  FuntaFestivalItem(
    id: 'fest_sby_tunjungan_night',
    title: 'Tunjungan Night Market & Jazz',
    city: 'Surabaya',
    venue: 'Tunjungan Street',
    startDate: '2027-03-27',
    dateLabel: 'Mar 27–29, 2027',
    summary:
        'Art Deco street lighting, brass jazz ensembles & East Javanese bites.',
    imageAsset: 'assets/images/dest_jalan_tunjungan_surabaya_1797841412846.jpg',
    destinationId: 'dest_sby_07',
  ),
  FuntaFestivalItem(
    id: 'fest_sby_shopping_food',
    title: 'Surabaya Shopping & Food Fest',
    city: 'Surabaya',
    venue: 'Tunjungan Plaza',
    startDate: '2027-05-29',
    dateLabel: 'May 29–31, 2027',
    summary:
        'Late-night retail deals, regional chef tastings & atrium music stages.',
    imageAsset: 'assets/images/dest_tunjungan_plaza_surabaya_1797841268881.jpg',
    destinationId: 'dest_sby_06',
  ),
  FuntaFestivalItem(
    id: 'fest_sby_north_quay',
    title: 'North Quay Harbor Sunset Fest',
    city: 'Surabaya',
    venue: 'Tanjung Perak Pier',
    startDate: '2027-08-08',
    dateLabel: 'Aug 8–9, 2027',
    summary:
        'Rooftop harbor music, grilled seafood deck & Suramadu twilight views.',
    imageAsset: 'assets/images/dest_surabaya_north_quay_1797841268325.jpg',
    destinationId: 'dest_sby_03',
  ),
  FuntaFestivalItem(
    id: 'fest_sby_sampoerna',
    title: 'Sampoerna Vintage Heritage Tour',
    city: 'Surabaya',
    venue: 'North Surabaya',
    startDate: '2027-10-02',
    dateLabel: 'Oct 2–4, 2027',
    summary:
        'Classic colonial bus loop, vintage photo exhibition & courtyard cafe fair.',
    imageAsset: 'assets/images/dest_house_sampoerna_surabaya_1797841268124.jpg',
    destinationId: 'dest_sby_02',
  ),
  FuntaFestivalItem(
    id: 'fest_sby_heroes',
    title: 'Surabaya Heroes Cultural Parade',
    city: 'Surabaya',
    venue: 'Tugu Pahlawan',
    startDate: '2027-11-10',
    dateLabel: 'Nov 10–12, 2027',
    summary: 'Historical parade, night light show & local food bazaar.',
    imageAsset: 'assets/images/dest_tugu_pahlawan_surabaya_1797841267342.jpg',
    destinationId: 'dest_sby_01',
  ),

  // Denpasar (5)
  FuntaFestivalItem(
    id: 'fest_dps_bajra_sandhi',
    title: 'Bajra Sandhi Cultural Dawn',
    city: 'Denpasar',
    venue: 'Puputan Renon Square',
    startDate: '2027-01-10',
    dateLabel: 'Jan 10–11, 2027',
    summary:
        'Sunrise wellness walk, Balinese gamelan & traditional morning market.',
    imageAsset: 'assets/images/dest_bajra_sandhi_denpasar_1797841321483.jpg',
    destinationId: 'dest_dps_01',
  ),
  FuntaFestivalItem(
    id: 'fest_dps_museum_expo',
    title: 'Museum Bali Mask & Textile Expo',
    city: 'Denpasar',
    venue: 'East Denpasar',
    startDate: '2027-04-03',
    dateLabel: 'Apr 3–5, 2027',
    summary:
        'Ceremonial mask carving demos, endek weaving & courtyard dance recitals.',
    imageAsset: 'assets/images/dest_museum_bali_denpasar_1797841317615.jpg',
    destinationId: 'dest_dps_04',
  ),
  FuntaFestivalItem(
    id: 'fest_dps_arts',
    title: 'Bali Arts Festival 2027',
    city: 'Denpasar',
    venue: 'Taman Budaya Art Center',
    startDate: '2027-06-14',
    dateLabel: 'Jun 14–Jul 12, 2027',
    summary: 'Traditional dance parade, gamelan & Balinese craft showcase.',
    imageAsset: 'assets/images/dest_pantai_sanur_denpasar_1797841319598.jpg',
    destinationId: 'dest_dps_02',
  ),
  FuntaFestivalItem(
    id: 'fest_dps_sanur_kite',
    title: 'Sanur Village Kite & Boat Fest',
    city: 'Denpasar',
    venue: 'Mertasari Beach',
    startDate: '2027-08-28',
    dateLabel: 'Aug 28–30, 2027',
    summary:
        'Colorful jukung regatta, Balinese kite flying & breezy beachfront music.',
    imageAsset: 'assets/images/dest_mertasari_denpasar_1797841415594.jpg',
    destinationId: 'dest_dps_10',
  ),
  FuntaFestivalItem(
    id: 'fest_dps_sindhu_night',
    title: 'Sindhu Beach Night Culinary Fest',
    city: 'Denpasar',
    venue: 'Sanur Night Market',
    startDate: '2027-12-18',
    dateLabel: 'Dec 18–20, 2027',
    summary:
        'Lantern-lit night market with charcoal seafood, satay & acoustic sets.',
    imageAsset: 'assets/images/dest_sindhu_market_denpasar_1797841323290.jpg',
    destinationId: 'dest_dps_07',
  ),
];

/// All festivals sorted chronologically ascending by [FuntaFestivalItem.startDate].
final List<FuntaFestivalItem> funtaFestivals2026 = List.unmodifiable(
  [..._unsortedFuntaFestivals]
    ..sort((a, b) => a.startDate.compareTo(b.startDate)),
);
