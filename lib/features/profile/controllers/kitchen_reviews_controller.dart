import 'package:get/get.dart';

import '../../menu/models/review_model.dart';
import '../../../core/repositories/menu_repository.dart';

class KitchenReviewsController extends GetxController {
  KitchenReviewsController(this._menuRepository);

  final MenuRepository _menuRepository;

  static const int pageLimit = 25;

  final reviews = <ReviewModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final errorMessage = RxnString();

  final totalSize = 0.obs;
  final currentOffset = 1.obs;
  final hasMore = false.obs;

  /// `null` means All ratings; `1..5` filters by rounded star rating.
  final selectedStarFilter = RxnInt();

  @override
  void onInit() {
    super.onInit();
    loadReviews(refresh: true);
  }

  List<ReviewModel> get filteredReviews {
    final star = selectedStarFilter.value;
    if (star == null) return reviews;
    return reviews.where((r) => r.rating.round().clamp(1, 5) == star).toList();
  }

  double get averageRating {
    if (reviews.isEmpty) return 0;
    final sum = reviews.fold<double>(0, (acc, r) => acc + r.rating);
    return sum / reviews.length;
  }

  /// Counts for each star level (keys: 5, 4, 3, 2, 1).
  Map<int, int> get ratingDistribution {
    final counts = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in reviews) {
      final bucket = r.rating.round().clamp(1, 5);
      counts[bucket] = (counts[bucket] ?? 0) + 1;
    }
    return counts;
  }

  int get displayTotalCount =>
      totalSize.value > 0 ? totalSize.value : reviews.length;

  void setStarFilter(int? star) {
    selectedStarFilter.value = star;
  }

  Future<void> loadReviews({bool refresh = false}) async {
    if (refresh) {
      isLoading.value = true;
      errorMessage.value = null;
      currentOffset.value = 1;
    } else {
      if (isLoadingMore.value || !hasMore.value) return;
      isLoadingMore.value = true;
    }

    final targetOffset = refresh ? 1 : currentOffset.value + 1;

    try {
      final page = await _menuRepository.fetchRestaurantReviews(
        limit: pageLimit,
        offset: targetOffset,
      );
      if (refresh) {
        reviews.assignAll(page.items);
      } else {
        final existingIds = reviews.map((e) => e.id).toSet();
        final newItems = page.items.where((e) => !existingIds.contains(e.id));
        reviews.addAll(newItems);
      }

      currentOffset.value = targetOffset;
      totalSize.value = page.totalSize;
      final effectiveTotal = page.totalSize;
      hasMore.value = effectiveTotal > 0
          ? reviews.length < effectiveTotal && page.items.isNotEmpty
          : page.items.length >= pageLimit;
      errorMessage.value = null;
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '').trim();
      errorMessage.value =
          message.isNotEmpty ? message : 'Failed to load kitchen reviews.';
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMore() => loadReviews(refresh: false);
}
