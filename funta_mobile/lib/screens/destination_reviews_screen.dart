import 'package:material_ui/material_ui.dart';
import '../data/reviews_data.dart';
import '../models/destination_model.dart';
import '../repositories/funta_api_repository.dart';
import '../services/active_trip_progress_service.dart';
import '../theme/funta_theme.dart';
import '../widgets/funta_smart_image.dart';

enum _ReviewFilter { all, withPhotos, fiveStars }

class DestinationReviewsScreen extends StatefulWidget {
  final FuntaDestinationItem destination;
  final bool autoFocusComposer;

  const DestinationReviewsScreen({
    super.key,
    required this.destination,
    this.autoFocusComposer = false,
  });

  @override
  State<DestinationReviewsScreen> createState() =>
      _DestinationReviewsScreenState();
}

class _DestinationReviewsScreenState extends State<DestinationReviewsScreen> {
  final GlobalKey _composerKey = GlobalKey();
  final TextEditingController _commentCtrl = TextEditingController();
  final FocusNode _commentFocus = FocusNode();

  _ReviewFilter _filter = _ReviewFilter.all;
  int _selectedRating = 5;
  final Set<String> _selectedTags = {'Great View'};
  final List<String> _attachedPhotos = [];

  @override
  void initState() {
    super.initState();
    _loadApiReviews();
    if (widget.autoFocusComposer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToComposer(focusInput: true);
      });
    }
  }

  Future<void> _loadApiReviews() async {
    try {
      final raw = await FuntaApiRepository.instance.fetchDestinationReviews(
        widget.destination.id,
      );
      if (!mounted) return;
      FuntaReviewStore.mergeApiReviews(widget.destination.id, raw);
      setState(() {});
    } catch (_) {
      // Keep local fallback reviews if API call fails.
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          duration: const Duration(milliseconds: 2200),
        ),
      );
  }

  void _scrollToComposer({bool focusInput = false}) {
    final ctx = _composerKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: 0.15,
      ).then((_) {
        if (focusInput && mounted) {
          _commentFocus.requestFocus();
        }
      });
    }
  }

  void _handleAddPhoto() {
    final fallbackAsset = widget.destination.imageAsset;
    if (fallbackAsset == null || fallbackAsset.isEmpty) {
      _showToast('No photo available to attach right now.');
      return;
    }
    if (_attachedPhotos.length >= 2) {
      _showToast('You can attach up to 2 photos per review.');
      return;
    }
    setState(() {
      _attachedPhotos.add(fallbackAsset);
    });
    _showToast('Photo attached to your review.');
  }

  Future<void> _handleSubmitReview() async {
    final text = _commentCtrl.text.trim();
    if (text.length < 4) {
      _showToast('Please write a short review before submitting.');
      _commentFocus.requestFocus();
      return;
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    final visitedLabel = 'Visited ${months[now.month - 1]} ${now.year}';
    final chosenTags = _selectedTags.isNotEmpty
        ? _selectedTags.toList()
        : const ['Great View'];
    final token = ActiveTripProgressService.instance.authToken;
    String reviewId = 'rev_user_${now.millisecondsSinceEpoch}';
    String author = 'Indra Pratama';
    String initials = 'IP';

    if (token != null && token.isNotEmpty) {
      try {
        final created =
            await FuntaApiRepository.instance.submitDestinationReview(
          token: token,
          destinationId: widget.destination.id,
          rating: _selectedRating,
          comment: text,
          tags: chosenTags,
        );
        reviewId = (created['id'] as String?) ?? reviewId;
        author = (created['author'] as String?) ?? author;
        initials = (created['initials'] as String?) ?? initials;
      } catch (_) {
        // Fall back to local store so submission still feels responsive.
      }
    }

    if (!mounted) return;
    final newReview = FuntaDestinationReview(
      id: reviewId,
      author: author,
      initials: initials,
      avatarBg: const Color(0xFFE6E4FF),
      avatarText: const Color(0xFF4F44EB),
      visitedLabel: visitedLabel,
      rating: _selectedRating,
      comment: text,
      tags: chosenTags,
      photoAssets: List<String>.from(_attachedPhotos),
      helpfulCount: 0,
      isUserSubmitted: true,
    );

    setState(() {
      FuntaReviewStore.addReview(widget.destination.id, newReview);
      _commentCtrl.clear();
      _attachedPhotos.clear();
      _selectedRating = 5;
      _filter = _ReviewFilter.all;
    });
    _commentFocus.unfocus();
    _showToast('Thanks! Your review has been published.');
  }

  void _openPhotoPreview(String assetPath) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: FuntaSmartImage(
                assetPath,
                fit: BoxFit.contain,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.black.withValues(alpha: 0.6),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () => Navigator.of(ctx).pop(),
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dest = widget.destination;
    final shortName = dest.title.split('(').first.trim();
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final summary = FuntaReviewStore.buildSummary(dest);

    final filteredReviews = summary.reviews.where((r) {
      if (_filter == _ReviewFilter.withPhotos) return r.photoAssets.isNotEmpty;
      if (_filter == _ReviewFilter.fiveStars) return r.rating == 5;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFCFBFF),
      body: Column(
        children: [
          // Header App Bar
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, topInset + 12, 20, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFF0EFF6)),
              ),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F2FC),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: FuntaColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reviews & Photos',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.36,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        dest.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: FuntaColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () => _scrollToComposer(focusInput: true),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEECFF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Write Review',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF5348F5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 32 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating Breakdown Summary Card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3FF),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          SizedBox(
                            width: 92,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  summary.averageRating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 36,
                                    height: 1.05,
                                    letterSpacing: -1.0,
                                    fontWeight: FontWeight.w800,
                                    color: FuntaColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (index) {
                                    final filled =
                                        index + 1 <= summary.averageRating.round();
                                    return Icon(
                                      Icons.star_rounded,
                                      size: 15,
                                      color: filled
                                          ? FuntaColors.tertiaryFixedDim
                                          : FuntaColors.tertiaryFixedDim
                                              .withValues(alpha: 0.45),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${FuntaReviewStore.formatCommaNumber(summary.totalReviews)} reviews',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            color: const Color(0xFFE1DDF7),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [5, 4, 3, 2, 1].map((star) {
                                final count = summary.distribution[star] ?? 0;
                                final fraction = summary.totalReviews > 0
                                    ? (count / summary.totalReviews).clamp(0.02, 1.0)
                                    : 0.02;
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3.5),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 12,
                                        child: Text(
                                          '$star',
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: FuntaColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          child: LinearProgressIndicator(
                                            value: fraction,
                                            minHeight: 7,
                                            backgroundColor:
                                                const Color(0xFFE6E3F8),
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                    Color>(Color(0xFF5F55FF)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Traveler Photos
                  if (summary.photos.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Traveler Photos',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: FuntaColors.onSurface,
                          ),
                        ),
                        Text(
                          '${summary.totalPhotos} photos',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF5A4FF5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 96,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: summary.photos.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, idx) {
                          final photo = summary.photos[idx];
                          final isLast = idx == summary.photos.length - 1 &&
                              summary.totalPhotos > summary.photos.length;
                          return GestureDetector(
                            onTap: () => _openPhotoPreview(photo),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                width: 104,
                                height: 96,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    FuntaSmartImage(photo, fit: BoxFit.cover),
                                    if (isLast)
                                      Container(
                                        color: Colors.black
                                            .withValues(alpha: 0.45),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '+${summary.totalPhotos - summary.photos.length + 1}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Rate & Write a Review Card
                  Container(
                    key: _composerKey,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFEEEBF8)),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF1A1A2C).withValues(alpha: 0.055),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Rate & Write a Review',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: FuntaColors.onSurface,
                              ),
                            ),
                            Text(
                              '$_selectedRating / 5 Stars',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: FuntaColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: List.generate(5, (index) {
                            final star = index + 1;
                            final active = star <= _selectedRating;
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedRating = star),
                                child: Icon(
                                  Icons.star_rounded,
                                  size: 32,
                                  color: active
                                      ? FuntaColors.tertiaryFixedDim
                                      : const Color(0xFFDCD8EE),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: funtaReviewTags.map((tag) {
                            final active = _selectedTags.contains(tag);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (active) {
                                    _selectedTags.remove(tag);
                                  } else {
                                    _selectedTags.add(tag);
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? const Color(0xFFEFECFF)
                                      : const Color(0xFFF6F4FF),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: active
                                        ? const Color(0xFF6A60FF)
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: active
                                        ? const Color(0xFF4F44EB)
                                        : FuntaColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _commentCtrl,
                          focusNode: _commentFocus,
                          minLines: 4,
                          maxLines: 5,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: FuntaColors.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'Share your experience visiting $shortName...',
                            hintStyle: const TextStyle(
                              fontSize: 13.5,
                              color: FuntaColors.outline,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF5F3FF),
                            contentPadding: const EdgeInsets.all(14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: Color(0xFF8C84FF),
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                        if (_attachedPhotos.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: List.generate(
                              _attachedPhotos.length,
                              (idx) => Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: FuntaSmartImage(
                                      _attachedPhotos[idx],
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () => _attachedPhotos.removeAt(idx),
                                      ),
                                      child: Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.65),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 13,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            InkWell(
                              onTap: _handleAddPhoto,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 46,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFE4E0F7),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 18,
                                      color: Color(0xFF4F44EB),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Add Photo',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF4F44EB),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF655BFF),
                                        Color(0xFF564AF4),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF5E54FF)
                                            .withValues(alpha: 0.25),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _handleSubmitReview,
                                      borderRadius: BorderRadius.circular(14),
                                      child: const Center(
                                        child: Text(
                                          'Submit Review',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Reviews List Header + Filters
                  Row(
                    children: [
                      const Text(
                        'Traveler Reviews',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Row(
                            children: [
                              _FilterPill(
                                label: 'All',
                                active: _filter == _ReviewFilter.all,
                                onTap: () =>
                                    setState(() => _filter = _ReviewFilter.all),
                              ),
                              const SizedBox(width: 6),
                              _FilterPill(
                                label: 'With Photos',
                                active: _filter == _ReviewFilter.withPhotos,
                                onTap: () => setState(
                                    () => _filter = _ReviewFilter.withPhotos),
                              ),
                              const SizedBox(width: 6),
                              _FilterPill(
                                label: '5 Stars',
                                active: _filter == _ReviewFilter.fiveStars,
                                onTap: () => setState(
                                    () => _filter = _ReviewFilter.fiveStars),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Review Cards
                  if (filteredReviews.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F4FF),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFEBE8FF)),
                      ),
                      child: const Text(
                        'No reviews match this filter yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: FuntaColors.onSurface,
                        ),
                      ),
                    )
                  else
                    ...filteredReviews.map((review) {
                      final isHelpful = FuntaReviewStore.isHelpful(review.id);
                      final helpfulTotal =
                          review.helpfulCount + (isHelpful ? 1 : 0);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: const Color(0xFFEEEBF8)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF1A1A2C)
                                    .withValues(alpha: 0.04),
                                blurRadius: 22,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: review.avatarBg,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      review.initials,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: review.avatarText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          review.author,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          review.visitedLabel,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: FuntaColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF5E2),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 13,
                                          color: FuntaColors.tertiaryFixedDim,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          review.rating.toDouble().toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: FuntaColors.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                review.comment,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.52,
                                  color: Color(0xFF4C4B5F),
                                ),
                              ),
                              if (review.photoAssets.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 88,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: review.photoAssets.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (context, pIdx) {
                                      final photo = review.photoAssets[pIdx];
                                      return GestureDetector(
                                        onTap: () => _openPhotoPreview(photo),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          child: FuntaSmartImage(
                                            photo,
                                            width: 116,
                                            height: 88,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      review.tags.join(' · '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF5A4FF5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        FuntaReviewStore.toggleHelpful(
                                            review.id);
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(999),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isHelpful
                                            ? const Color(0xFFEFECFF)
                                            : const Color(0xFFF8F7FC),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: isHelpful
                                              ? const Color(0xFFCBC5FF)
                                              : const Color(0xFFECEAF5),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.thumb_up_outlined,
                                            size: 13.5,
                                            color: isHelpful
                                                ? const Color(0xFF4F44EB)
                                                : FuntaColors.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            'Helpful ($helpfulTotal)',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: isHelpful
                                                  ? const Color(0xFF4F44EB)
                                                  : FuntaColors
                                                      .onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF5C51F6) : const Color(0xFFF4F2FF),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : FuntaColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
