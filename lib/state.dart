import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'model.dart';
import 'social.dart';

class KalanState extends ChangeNotifier {
  String view = 'home';
  String returnTo = 'home';
  String? selectedId;
  String query = '';
  final List<PlaceTag> activeTags = [];
  DietIntent? intent;
  String sort = 'score';
  String? lastVoice;
  bool voiceOpen = false;
  String? flash;
  bool showBanner = true;
  String displayName = '陳淑芬';
  String role = 'self';
  List<ConditionId> conditionIds = [ConditionId.hypertension, ConditionId.diabetes];
  String? consentedAt = '2026-12-01T02:00:00.000Z';
  String textScale = 'lg';
  List<String> favourites = ['cheung-sau', 'green-leaf'];
  List<Review> extraReviews = [];
  List<Friend> friends = seedFriends();
  List<DishPost> posts = seedPosts();
  bool ready = false;

  static const _key = 'kalan-flutter-v1';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        final json = jsonDecode(raw) as Map<String, Object?>;
        displayName = (json['displayName'] as String?) ?? displayName;
        role = (json['role'] as String?) ?? role;
        conditionIds = [
          for (final name in (json['conditions'] as List? ?? []))
            ConditionId.values.byName(name as String),
        ];
        consentedAt = json['consentedAt'] as String?;
        textScale = (json['textScale'] as String?) ?? textScale;
        favourites = [for (final id in (json['favourites'] as List? ?? [])) id as String];
        extraReviews = [
          for (final item in (json['extraReviews'] as List? ?? []))
            Review.fromJson((item as Map).cast<String, Object?>()),
        ];
        if (json.containsKey('friends')) {
          friends = [
            for (final item in (json['friends'] as List? ?? []))
              Friend.fromJson((item as Map).cast<String, Object?>()),
          ];
        }
        if (json.containsKey('posts')) {
          posts = [
            for (final item in (json['posts'] as List? ?? []))
              DishPost.fromJson((item as Map).cast<String, Object?>()),
          ];
        }
        showBanner = (json['showBanner'] as bool?) ?? showBanner;
        if (consentedAt == null) view = 'onboard';
      }
    } catch (_) {
      /* keep demo profile */
    }
    ready = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'displayName': displayName,
        'role': role,
        'conditions': conditionIds.map((c) => c.name).toList(),
        'consentedAt': consentedAt,
        'textScale': textScale,
        'favourites': favourites,
        'extraReviews': extraReviews.map((r) => r.toJson()).toList(),
        'friends': friends.map((f) => f.toJson()).toList(),
        'posts': posts.map((p) => p.toJson()).toList(),
        'showBanner': showBanner,
      }),
    );
  }

  void _touch() {
    notifyListeners();
    _save();
  }

  void setView(String next) {
    view = next;
    voiceOpen = false;
    notifyListeners();
  }

  void openPlace(String id) {
    if (view == 'home' || view == 'search' || view == 'profile' || view == 'friends') returnTo = view;
    selectedId = id;
    view = 'place';
    notifyListeners();
  }

  void openReview() {
    view = 'review';
    notifyListeners();
  }

  void goBack() {
    view = (returnTo == 'place' || returnTo == 'review' || returnTo == 'onboard') ? 'home' : returnTo;
    notifyListeners();
  }

  void toggleFav(String id) {
    if (favourites.contains(id)) {
      favourites = favourites.where((x) => x != id).toList();
    } else {
      favourites = [...favourites, id];
    }
    _touch();
  }

  void toggleTag(PlaceTag tag) {
    if (activeTags.contains(tag)) {
      activeTags.remove(tag);
    } else {
      activeTags.add(tag);
    }
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setSort(String value) {
    sort = value;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    activeTags.clear();
    intent = null;
    lastVoice = null;
    notifyListeners();
  }

  void applyVoice({required String said, required String q, required List<PlaceTag> tags, DietIntent? nextDietIntent}) {
    query = q;
    activeTags
      ..clear()
      ..addAll(tags);
    intent = nextDietIntent;
    lastVoice = said;
    voiceOpen = false;
    view = 'search';
    sort = 'score';
    notifyListeners();
  }

  void setVoice(bool open) {
    voiceOpen = open;
    notifyListeners();
  }

  void setFlash(String? value) {
    flash = value;
    notifyListeners();
  }

  void dismissBanner() {
    showBanner = false;
    _touch();
  }

  void updateProfile({String? name, String? nextRole, String? scale}) {
    if (name != null) displayName = name;
    if (nextRole != null) role = nextRole;
    if (scale != null) textScale = scale;
    _touch();
  }

  void toggleCondition(ConditionId id) {
    if (conditionIds.contains(id)) {
      conditionIds = conditionIds.where((c) => c != id).toList();
    } else {
      conditionIds = [...conditionIds, id];
    }
    _touch();
  }

  void applyOcr() {
    final next = {...conditionIds, ConditionId.hypertension, ConditionId.diabetes, ConditionId.kidney};
    conditionIds = next.toList();
    _touch();
  }

  void addReview(Review review) {
    extraReviews = [review, ...extraReviews];
    view = 'place';
    flash = '已加上你的營養評價。';
    _touch();
  }

  void acceptFriend(String id) {
    friends = [for (final friend in friends) friend.id == id ? friend.copyWith(status: FriendStatus.accepted) : friend];
    flash = '已加上好友。';
    _touch();
  }

  void addFriend(String name) {
    final who = name.trim();
    if (who.isEmpty) return;
    friends = [
      ...friends,
      Friend(id: 'f-${DateTime.now().millisecondsSinceEpoch}', name: who, note: '好友', status: FriendStatus.accepted),
    ];
    flash = '已加上$who。';
    _touch();
  }

  void shareDish({required Place place, required Dish dish, required String caption}) {
    final author = displayName.trim().isEmpty ? '我' : displayName.trim();
    posts = [
      DishPost(
        id: 'p-${DateTime.now().millisecondsSinceEpoch}',
        authorId: 'me',
        author: author,
        placeId: place.id,
        dish: dish.name,
        caption: caption.trim(),
        description: describeDishPhoto(place, dish),
        createdAt: DateTime.now().toIso8601String().substring(0, 10),
      ),
      ...posts,
    ];
    flash = '已分享給好友。';
    _touch();
  }

  List<Suggestion> suggestions() => suggestPlaces(ranked: ranked(), friends: friends, posts: posts);

  String tasteLine() => learnedTaste(friends, posts);

  void resetDemo() {
    view = 'home';
    returnTo = 'home';
    selectedId = null;
    query = '';
    activeTags.clear();
    intent = null;
    sort = 'score';
    lastVoice = null;
    voiceOpen = false;
    flash = null;
    showBanner = true;
    displayName = '陳淑芬';
    role = 'self';
    conditionIds = [ConditionId.hypertension, ConditionId.diabetes];
    consentedAt = '2026-12-01T02:00:00.000Z';
    favourites = ['cheung-sau', 'green-leaf'];
    extraReviews = [];
    friends = seedFriends();
    posts = seedPosts();
    _touch();
  }

  void startBlank() {
    view = 'onboard';
    showBanner = false;
    displayName = '';
    role = 'self';
    conditionIds = [];
    consentedAt = null;
    favourites = [];
    extraReviews = [];
    friends = [];
    posts = [];
    _touch();
  }

  void completeOnboard({required String name, required String nextRole, required List<ConditionId> ids}) {
    displayName = name.trim();
    role = nextRole;
    conditionIds = ids;
    consentedAt = DateTime.now().toIso8601String();
    view = 'home';
    showBanner = false;
    _touch();
  }

  List<Ranked> ranked() => rankPlaces(conditionIds, extraReviews);

  List<Ranked> filtered() {
    final q = query.trim();
    final list = ranked().where((item) {
      final place = item.place;
      if (q.isNotEmpty) {
        final blob = [place.name, place.area, place.address, place.cuisine, place.blurb, ...place.dishes.map((d) => d.name)].join(' ');
        if (!blob.contains(q)) return false;
      }
      if (activeTags.any((t) => !place.tags.contains(t))) return false;
      return passesDietIntent(place, intent);
    }).toList();
    if (sort == 'distance') {
      list.sort((a, b) => a.place.distanceM.compareTo(b.place.distanceM));
    } else {
      list.sort((a, b) => b.score.score.compareTo(a.score.score));
    }
    return list;
  }
}
