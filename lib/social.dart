import 'model.dart';

enum FriendStatus { pending, accepted }

class Friend {
  Friend({required this.id, required this.name, required this.note, required this.status});
  final String id;
  final String name;
  final String note;
  final FriendStatus status;

  Friend copyWith({FriendStatus? status}) => Friend(id: id, name: name, note: note, status: status ?? this.status);

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'note': note, 'status': status.name};

  factory Friend.fromJson(Map<String, Object?> json) => Friend(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    note: json['note'] as String? ?? '',
    status: FriendStatus.values.byName(json['status'] as String? ?? 'accepted'),
  );
}

class DishPost {
  DishPost({
    required this.id,
    required this.authorId,
    required this.author,
    required this.placeId,
    required this.dish,
    required this.caption,
    required this.description,
    required this.createdAt,
  });
  final String id;
  final String authorId;
  final String author;
  final String placeId;
  final String dish;
  final String caption;
  final String description;
  final String createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'authorId': authorId,
    'author': author,
    'placeId': placeId,
    'dish': dish,
    'caption': caption,
    'description': description,
    'createdAt': createdAt,
  };

  factory DishPost.fromJson(Map<String, Object?> json) => DishPost(
    id: json['id'] as String? ?? '',
    authorId: json['authorId'] as String? ?? '',
    author: json['author'] as String? ?? '',
    placeId: json['placeId'] as String? ?? '',
    dish: json['dish'] as String? ?? '',
    caption: json['caption'] as String? ?? '',
    description: json['description'] as String? ?? '',
    createdAt: json['createdAt'] as String? ?? '',
  );
}

class Suggestion {
  Suggestion({required this.ranked, required this.reason, required this.dish, required this.authors});
  final Ranked ranked;
  final String reason;
  final String dish;
  final List<String> authors;
}

List<Friend> seedFriends() => [
  Friend(id: 'f-lee', name: '李太', note: '女兒', status: FriendStatus.accepted),
  Friend(id: 'f-chow', name: '周先生', note: '街坊', status: FriendStatus.accepted),
  Friend(id: 'f-ng', name: '吳太', note: '老友記', status: FriendStatus.pending),
];

List<DishPost> seedPosts() => [
  DishPost(
    id: 'p-1',
    authorId: 'f-lee',
    author: '李太',
    placeId: 'green-leaf',
    dish: '蒸魚茸豆腐',
    caption: '媽食得落，好軟。',
    description: describeDishPhoto(placeById('green-leaf')!, dishByName(placeById('green-leaf')!, '蒸魚茸豆腐')!),
    createdAt: '2026-12-20',
  ),
  DishPost(
    id: 'p-2',
    authorId: 'f-lee',
    author: '李太',
    placeId: 'cheung-sau',
    dish: '蒸水蛋',
    caption: '白粥配蒸蛋，湯另上。',
    description: describeDishPhoto(placeById('cheung-sau')!, dishByName(placeById('cheung-sau')!, '蒸水蛋')!),
    createdAt: '2026-12-18',
  ),
  DishPost(
    id: 'p-3',
    authorId: 'f-chow',
    author: '周先生',
    placeId: 'golden-hainan',
    dish: '白切雞（醬另上）',
    caption: '叫少飯，醬自己蘸。',
    description: describeDishPhoto(placeById('golden-hainan')!, dishByName(placeById('golden-hainan')!, '白切雞（醬另上）')!),
    createdAt: '2026-12-11',
  ),
  DishPost(
    id: 'p-4',
    authorId: 'f-chow',
    author: '周先生',
    placeId: 'bo-lin-sweet',
    dish: '芝麻糊',
    caption: '好香，但好甜。',
    description: describeDishPhoto(placeById('bo-lin-sweet')!, dishByName(placeById('bo-lin-sweet')!, '芝麻糊')!),
    createdAt: '2026-12-09',
  ),
];

Place? placeById(String id) {
  for (final place in places) {
    if (place.id == id) return place;
  }
  return null;
}

Dish? dishByName(Place place, String name) {
  for (final dish in place.dishes) {
    if (dish.name == name) return dish;
  }
  return null;
}

/// Demo stand-in for Gemini vision. Real Vertex calls stay off this build.
String describeDishPhoto(Place place, Dish dish) {
  final bits = <String>[];
  if (dish.flags.contains(DishFlag.soft)) bits.add('質地軟');
  if (dish.flags.contains(DishFlag.steamed)) bits.add('像是蒸的');
  if (dish.flags.contains(DishFlag.lowSodium)) bits.add('醬不多');
  if (dish.flags.contains(DishFlag.lowSugar)) bits.add('沒有甜醬');
  if (dish.flags.contains(DishFlag.highSugar)) bits.add('甜度高');
  if (dish.flags.contains(DishFlag.fried)) bits.add('外皮炸過');
  if (dish.flags.contains(DishFlag.highSodium)) bits.add('醬色偏深');
  if (dish.flags.contains(DishFlag.hardTexture)) bits.add('質地偏硬');
  final look = bits.isEmpty ? '一份家常小菜' : bits.join('、');
  return '相片裡是${place.name}的${dish.name}，$look。${dish.note}這是畫面描述，不是營養檢測。';
}

bool _canSee(String authorId, Set<String> accepted) => authorId == 'me' || accepted.contains(authorId);

List<Suggestion> suggestPlaces({
  required List<Ranked> ranked,
  required List<Friend> friends,
  required List<DishPost> posts,
}) {
  final accepted = {for (final friend in friends) if (friend.status == FriendStatus.accepted) friend.id};
  final byPlace = <String, List<DishPost>>{};
  for (final post in posts) {
    if (!_canSee(post.authorId, accepted)) continue;
    byPlace.putIfAbsent(post.placeId, () => []).add(post);
  }
  final out = <Suggestion>[];
  for (final item in ranked) {
    final shared = byPlace[item.place.id];
    if (shared == null || shared.isEmpty) continue;
    if (item.score.score < 50) continue;
    final authors = <String>[];
    for (final post in shared) {
      if (!authors.contains(post.author)) authors.add(post.author);
    }
    final dish = shared.first.dish;
    out.add(
      Suggestion(
        ranked: item,
        dish: dish,
        authors: authors,
        reason: '${authors.join('、')}分享過$dish。適合度 ${item.score.score}，${item.score.label}。',
      ),
    );
  }
  out.sort((a, b) => b.ranked.score.score.compareTo(a.ranked.score.score));
  return out;
}

String learnedTaste(List<Friend> friends, List<DishPost> posts) {
  final accepted = {for (final friend in friends) if (friend.status == FriendStatus.accepted) friend.id};
  final flags = <DishFlag>{};
  for (final post in posts) {
    if (!_canSee(post.authorId, accepted)) continue;
    final place = placeById(post.placeId);
    final dish = place == null ? null : dishByName(place, post.dish);
    if (dish == null) continue;
    flags.addAll(dish.flags);
  }
  final words = <String>[];
  if (flags.contains(DishFlag.soft) || flags.contains(DishFlag.steamed)) words.add('軟和蒸');
  if (flags.contains(DishFlag.lowSodium)) words.add('少醬');
  if (flags.contains(DishFlag.lowSugar)) words.add('少糖');
  if (words.isEmpty) return '未有足夠分享，先按餐牌適合度推薦。';
  return '學到你和好友常吃：${words.join('、')}。只會在適合度夠高的店裡用。';
}
