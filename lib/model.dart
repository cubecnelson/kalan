enum ConditionId { hypertension, diabetes, dysphagia, kidney, heart, gout }

enum PlaceTag { lowSalt, soft, smallPortion, vegetarian, takeout }

enum ReviewTag { lowSalt, soft, smallPortion, easySwallow, lowSugar, clearSoup, vegetarian }

enum DishFlag {
  highSodium,
  highSugar,
  hardTexture,
  highPotassium,
  highPurine,
  fried,
  soft,
  lowSodium,
  lowSugar,
  steamed,
}

enum DietIntent { lowSugar }

class ConditionInfo {
  const ConditionInfo(this.id, this.label, this.hint, this.tip);
  final ConditionId id;
  final String label;
  final String hint;
  final String tip;
}

const conditions = <ConditionInfo>[
  ConditionInfo(ConditionId.hypertension, '高血壓', '少鹽、少醬', '少醬汁和加工肉，奶茶先暫停。蒸、灼、白粥優先。'),
  ConditionInfo(ConditionId.diabetes, '糖尿病', '少糖、控主食', '糖水和加糖飲品先不要。主食食七分，蔬菜和蛋白質先行。'),
  ConditionInfo(ConditionId.dysphagia, '吞嚥困難', '軟餐、易吞', '選粥、蒸蛋、嫩豆腐和去骨魚。避開脆炸、碎骨和筋。'),
  ConditionInfo(ConditionId.kidney, '腎病', '留心湯水', '湯水留心鈉和鉀，叫湯渣分開。請再跟營養師的個別建議。'),
  ConditionInfo(ConditionId.heart, '心臟病', '少油少鹽', '少油炸、少肥肉、少醃味。蒸和煮比較輕。'),
  ConditionInfo(ConditionId.gout, '痛風', '少濃湯內臟', '少內臟、少濃肉湯、少甜飲。水分限制請先問醫生。'),
];

const placeTagLabel = <PlaceTag, String>{
  PlaceTag.lowSalt: '低鹽',
  PlaceTag.soft: '軟餐',
  PlaceTag.smallPortion: '小份',
  PlaceTag.vegetarian: '素食',
  PlaceTag.takeout: '外賣',
};

const reviewTagLabel = <ReviewTag, String>{
  ReviewTag.lowSalt: '低鹽',
  ReviewTag.soft: '軟餐',
  ReviewTag.smallPortion: '份量剛好',
  ReviewTag.easySwallow: '易吞嚥',
  ReviewTag.lowSugar: '少糖',
  ReviewTag.clearSoup: '湯可分開',
  ReviewTag.vegetarian: '素食',
};

const flagLabel = <DishFlag, String>{
  DishFlag.highSodium: '鈉偏高',
  DishFlag.highSugar: '糖偏高',
  DishFlag.hardTexture: '質地偏硬',
  DishFlag.highPotassium: '鉀偏高',
  DishFlag.highPurine: '普林偏高',
  DishFlag.fried: '油炸',
  DishFlag.soft: '軟',
  DishFlag.lowSodium: '低鈉',
  DishFlag.lowSugar: '少糖',
  DishFlag.steamed: '蒸',
};

class Dish {
  const Dish(this.name, this.flags, this.note);
  final String name;
  final List<DishFlag> flags;
  final String note;
}

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.mark,
    required this.area,
    required this.address,
    required this.cuisine,
    required this.distanceM,
    required this.rating,
    required this.reviewCount,
    required this.openMin,
    required this.closeMin,
    required this.hours,
    required this.price,
    required this.tags,
    required this.blurb,
    required this.dishes,
  });
  final String id;
  final String name;
  final String mark;
  final String area;
  final String address;
  final String cuisine;
  final int distanceM;
  final double rating;
  final int reviewCount;
  final int openMin;
  final int closeMin;
  final String hours;
  final String price;
  final List<PlaceTag> tags;
  final String blurb;
  final List<Dish> dishes;
}

class Review {
  Review({
    required this.id,
    required this.placeId,
    required this.author,
    required this.tags,
    required this.text,
    required this.createdAt,
  });
  final String id;
  final String placeId;
  final String author;
  final List<ReviewTag> tags;
  final String text;
  final String createdAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'placeId': placeId,
        'author': author,
        'tags': tags.map((t) => t.name).toList(),
        'text': text,
        'createdAt': createdAt,
      };

  factory Review.fromJson(Map<String, Object?> json) => Review(
        id: json['id']! as String,
        placeId: json['placeId']! as String,
        author: json['author']! as String,
        tags: [
          for (final name in (json['tags'] as List))
            ReviewTag.values.byName(name as String),
        ],
        text: json['text']! as String,
        createdAt: json['createdAt']! as String,
      );
}

class VoicePhrase {
  const VoicePhrase(this.text, this.tags, this.intent, this.reply);
  final String text;
  final List<PlaceTag> tags;
  final DietIntent? intent;
  final String reply;
}

const voicePhrases = <VoicePhrase>[
  VoicePhrase('附近有冇低鹽、適合高血壓嘅？', [PlaceTag.lowSalt], null, '幫你搵低鹽嘅選擇。'),
  VoicePhrase('想食軟啲，粥或者蒸蛋。', [PlaceTag.soft], null, '幫你搵軟餐，例如粥同蒸蛋。'),
  VoicePhrase('有糖尿病，唔好太甜。', [], DietIntent.lowSugar, '避開糖水舖同太甜嘅選擇。'),
  VoicePhrase('素食，可以外賣。', [PlaceTag.vegetarian, PlaceTag.takeout], null, '幫你搵素食外賣。'),
];

const places = <Place>[
  Place(
    id: 'wing-lok',
    name: '康樂冰室',
    mark: '茶',
    area: '將軍澳',
    address: '將軍澳唐俊街 12 號',
    cuisine: '茶餐廳',
    distanceM: 280,
    rating: 4.1,
    reviewCount: 860,
    openMin: 7 * 60,
    closeMin: 18 * 60,
    hours: '07:00–18:00',
    price: '人均約 \$70',
    tags: [PlaceTag.takeout],
    blurb: '傳統茶餐廳，全日早餐和奶茶出名。醬汁和飲品多數偏甜、偏鹹。',
    dishes: [
      Dish('凍奶茶', [DishFlag.highSugar], '預設加糖，要少甜請先講。'),
      Dish('火腿通粉', [DishFlag.highSodium], '火腿和醬都偏鹹。'),
      Dish('餐蛋公仔麵', [DishFlag.highSodium], '湯底鹹，不建議喝完。'),
      Dish('白灼菜心', [DishFlag.steamed, DishFlag.lowSodium], '相對清淡，可以單點。'),
    ],
  ),
  Place(
    id: 'cheung-sau',
    name: '長壽粥品',
    mark: '粥',
    area: '坑口',
    address: '坑口明德邨街市 2 樓',
    cuisine: '粥品',
    distanceM: 420,
    rating: 4.5,
    reviewCount: 540,
    openMin: 6 * 60 + 30,
    closeMin: 21 * 60 + 30,
    hours: '06:30–21:30',
    price: '人均約 \$45',
    tags: [PlaceTag.lowSalt, PlaceTag.soft, PlaceTag.smallPortion, PlaceTag.takeout],
    blurb: '以白粥和蒸蛋為主。湯底可以另上，店員肯跟少鹽。',
    dishes: [
      Dish('白粥配菜心', [DishFlag.lowSodium, DishFlag.soft], '質地綿，適合慢慢吃。'),
      Dish('蒸水蛋', [DishFlag.soft, DishFlag.lowSodium, DishFlag.steamed], '嫩滑，幾乎不用嚼。'),
      Dish('皮蛋瘦肉粥', [DishFlag.highSodium], '皮蛋和肉碎都偏鹹。'),
      Dish('油條', [DishFlag.fried, DishFlag.hardTexture], '脆、油，吞嚥困難不宜。'),
    ],
  ),
  Place(
    id: 'green-leaf',
    name: '綠葉健康飯堂',
    mark: '葉',
    area: '寶寧',
    address: '將軍澳寶寧路 2 號',
    cuisine: '家常小菜',
    distanceM: 860,
    rating: 4.3,
    reviewCount: 210,
    openMin: 11 * 60,
    closeMin: 20 * 60,
    hours: '11:00–20:00',
    price: '人均約 \$80',
    tags: [PlaceTag.lowSalt, PlaceTag.soft, PlaceTag.smallPortion, PlaceTag.takeout],
    blurb: '醫院附近的小飯堂，主打少鹽少油。有軟餐和小份飯。',
    dishes: [
      Dish('蒸魚茸豆腐', [DishFlag.soft, DishFlag.lowSodium, DishFlag.steamed], '去骨，質地軟。'),
      Dish('白灼時蔬', [DishFlag.steamed, DishFlag.lowSodium], '醬另上。'),
      Dish('蒸蛋羹', [DishFlag.soft, DishFlag.lowSodium, DishFlag.lowSugar, DishFlag.steamed], '無糖，滑。'),
      Dish('清蒸肉餅', [DishFlag.steamed, DishFlag.lowSodium], '未加濃醬。'),
    ],
  ),
  Place(
    id: 'harbour-steam',
    name: '海港蒸氣小廚',
    mark: '蒸',
    area: '日出康城',
    address: '日出康城康城路 1 號',
    cuisine: '蒸氣粵菜',
    distanceM: 1400,
    rating: 4.4,
    reviewCount: 980,
    openMin: 11 * 60,
    closeMin: 22 * 60,
    hours: '11:00–22:00',
    price: '人均約 \$120',
    tags: [PlaceTag.smallPortion],
    blurb: '蒸籠為主。點心醬可以分開要，甜點要自己避開。',
    dishes: [
      Dish('時菜蒸魚', [DishFlag.steamed, DishFlag.lowSodium], '魚肉嫩，叫店員少淋醬。'),
      Dish('蒸水蛋', [DishFlag.soft, DishFlag.lowSodium, DishFlag.steamed], '質地軟。'),
      Dish('蝦餃', [DishFlag.steamed], '有鹹味，不要再蘸很多醬油。'),
      Dish('馬拉糕', [DishFlag.highSugar, DishFlag.soft], '甜點，血糖高要少。'),
    ],
  ),
  Place(
    id: 'bo-lin-sweet',
    name: '寶琳糖水',
    mark: '糖',
    area: '寶琳',
    address: '寶琳港鐵站 B 出口',
    cuisine: '糖水',
    distanceM: 1900,
    rating: 4.6,
    reviewCount: 1200,
    openMin: 12 * 60,
    closeMin: 23 * 60,
    hours: '12:00–23:00',
    price: '人均約 \$40',
    tags: [PlaceTag.takeout, PlaceTag.soft],
    blurb: '經典糖水舖，甜度高，質地多數軟。有一款無糖豆腐花，要開口問。',
    dishes: [
      Dish('芝麻糊', [DishFlag.highSugar, DishFlag.soft], '很甜，也很稠。'),
      Dish('楊枝甘露', [DishFlag.highSugar], '含糖漿和椰奶。'),
      Dish('燉蛋白', [DishFlag.soft, DishFlag.highSugar], '軟，但有糖。'),
      Dish('無糖豆腐花', [DishFlag.soft, DishFlag.lowSugar], '要指定無糖，不是每更都有。'),
    ],
  ),
  Place(
    id: 'tsui-yuen',
    name: '翠園素食',
    mark: '素',
    area: '將軍澳中心',
    address: '將軍澳中心地下 G12',
    cuisine: '素菜',
    distanceM: 650,
    rating: 4.2,
    reviewCount: 430,
    openMin: 11 * 60,
    closeMin: 21 * 60,
    hours: '11:00–21:00',
    price: '人均約 \$90',
    tags: [PlaceTag.vegetarian, PlaceTag.takeout],
    blurb: '素菜選擇多。仿肉菜式用醬較多，清炒菜相對清淡。',
    dishes: [
      Dish('羅漢齋', [DishFlag.highSodium], '醬色重，鈉偏高。'),
      Dish('清炒白菜', [DishFlag.lowSodium], '少醬時比較適合。'),
      Dish('素魚柳', [DishFlag.fried], '外皮脆，吞嚥要留意。'),
      Dish('芒果布甸', [DishFlag.highSugar], '甜品。'),
    ],
  ),
  Place(
    id: 'fish-noodle',
    name: '鮮味魚湯米線',
    mark: '魚',
    area: '調景嶺',
    address: '調景嶺彩明街 8 號',
    cuisine: '米線',
    distanceM: 2100,
    rating: 4.0,
    reviewCount: 300,
    openMin: 7 * 60,
    closeMin: 20 * 60 + 30,
    hours: '07:00–20:30',
    price: '人均約 \$55',
    tags: [PlaceTag.takeout],
    blurb: '魚湯鮮，但湯底濃。可以要求湯另上，只吃麵和菜。',
    dishes: [
      Dish('清魚湯米線', [DishFlag.highPurine, DishFlag.highSodium], '濃湯，痛風和腎病要小心。'),
      Dish('湯另上配菜心', [DishFlag.lowSodium], '較可控。'),
      Dish('蒸魚塊', [DishFlag.steamed, DishFlag.soft, DishFlag.lowSodium], '去骨要再確認。'),
      Dish('炸釀茄子', [DishFlag.fried, DishFlag.hardTexture], '油炸，質地偏韌。'),
    ],
  ),
  Place(
    id: 'golden-hainan',
    name: '金鳳海南雞',
    mark: '雞',
    area: '坑口',
    address: '坑口培成路 18 號',
    cuisine: '海南雞',
    distanceM: 510,
    rating: 4.3,
    reviewCount: 760,
    openMin: 10 * 60 + 30,
    closeMin: 21 * 60,
    hours: '10:30–21:00',
    price: '人均約 \$75',
    tags: [PlaceTag.smallPortion, PlaceTag.takeout],
    blurb: '雞飯為主。醬汁鹹，白切雞可以醬另上，並叫少飯。',
    dishes: [
      Dish('白切雞（醬另上）', [DishFlag.steamed, DishFlag.lowSodium], '自己決定蘸多少。'),
      Dish('標準雞飯', [DishFlag.highSodium], '醬和飯量都偏多。'),
      Dish('例湯', [DishFlag.highPurine, DishFlag.highSodium], '濃，痛風不宜。'),
      Dish('少飯套餐', [], '主食較可控。'),
    ],
  ),
];

final seedReviews = <Review>[
  Review(id: 'seed-1', placeId: 'cheung-sau', author: '李太 · 照顧者', tags: [ReviewTag.lowSalt, ReviewTag.soft, ReviewTag.clearSoup], text: '媽媽點了白粥和蒸蛋，湯另外上。店員願意少鹽，份量也不誇張。', createdAt: '2026-11-02'),
  Review(id: 'seed-2', placeId: 'cheung-sau', author: '周先生', tags: [ReviewTag.soft, ReviewTag.smallPortion], text: '白粥夠綿。皮蛋瘦肉粥偏鹹，血壓高就不要了。', createdAt: '2026-10-18'),
  Review(id: 'seed-3', placeId: 'green-leaf', author: '社工阿敏', tags: [ReviewTag.lowSalt, ReviewTag.soft, ReviewTag.smallPortion, ReviewTag.easySwallow], text: '醫院附近。蒸魚茸豆腐很軟、少油，適合剛出院、要吃軟的長輩。', createdAt: '2026-12-06'),
  Review(id: 'seed-4', placeId: 'green-leaf', author: '陳先生 · 照顧者', tags: [ReviewTag.lowSalt, ReviewTag.lowSugar], text: '有小份飯。白灼菜和蒸蛋很合適，醬可以完全不要。', createdAt: '2026-09-21'),
  Review(id: 'seed-5', placeId: 'harbour-steam', author: '黃女士', tags: [ReviewTag.smallPortion, ReviewTag.clearSoup], text: '蒸魚新鮮，醬汁可以分開。蝦餃仍有鹹味，不要蘸太多醬油。', createdAt: '2026-11-28'),
  Review(id: 'seed-6', placeId: 'wing-lok', author: '張太', tags: [], text: '奶茶很甜，通粉很鹹。如果只點白灼菜心還可以，不建議作為血壓或血糖高的日常選擇。', createdAt: '2026-08-14'),
  Review(id: 'seed-7', placeId: 'bo-lin-sweet', author: '林婆婆', tags: [ReviewTag.soft], text: '芝麻糊很軟，但很甜。有無糖豆腐花，要開口問，不是每碗都無糖。', createdAt: '2026-12-12'),
  Review(id: 'seed-8', placeId: 'tsui-yuen', author: '何先生', tags: [ReviewTag.vegetarian], text: '素菜多。羅漢齋偏鹹，清炒白菜比較清淡，可以外賣。', createdAt: '2026-10-03'),
  Review(id: 'seed-9', placeId: 'fish-noodle', author: '吳太 · 照顧者', tags: [ReviewTag.clearSoup], text: '魚湯鮮，但很濃。叫了湯另上，配菜心，爸爸比較吃得下。', createdAt: '2026-07-19'),
  Review(id: 'seed-10', placeId: 'golden-hainan', author: '馬先生', tags: [ReviewTag.smallPortion], text: '白切雞可以醬另上，叫少飯。例湯不要，對痛風不友好。', createdAt: '2026-11-09'),
];

class ScoreResult {
  const ScoreResult(this.score, this.label, this.good, this.watch);
  final int score;
  final String label;
  final List<String> good;
  final List<String> watch;
}

class CommunityScore {
  const CommunityScore(this.score, this.count);
  final int score;
  final int count;
}

class Ranked {
  const Ranked(this.place, this.score, this.reviews, this.community);
  final Place place;
  final ScoreResult score;
  final List<Review> reviews;
  final CommunityScore? community;
}

String conditionLabel(ConditionId id) => conditions.firstWhere((c) => c.id == id).label;

List<String> guidanceTips(List<ConditionId> ids) {
  if (ids.isEmpty) return const ['未選擇健康狀況。可先看附近餐廳，或到「我的」加上狀況，提示會更貼身。'];
  return [for (final c in conditions) if (ids.contains(c.id)) c.tip];
}

int hkMinutes(DateTime now) {
  final hk = now.toUtc().add(const Duration(hours: 8));
  return hk.hour * 60 + hk.minute;
}

bool isOpen(Place place, [DateTime? now]) {
  final mins = hkMinutes(now ?? DateTime.now());
  return mins >= place.openMin && mins < place.closeMin;
}

String formatDistance(int m) => m < 1000 ? '$m 米' : '${(m / 1000).toStringAsFixed(1)} 公里';

int walkMinutes(int m) => (m / 80).round().clamp(1, 999);

String formatZhDate(String iso) {
  final d = DateTime.tryParse(iso.contains('T') ? iso : '${iso}T00:00:00+08:00');
  if (d == null) return iso;
  final hk = d.toUtc().add(const Duration(hours: 8));
  return '${hk.month}月${hk.day}日';
}

String formatZhToday([DateTime? now]) {
  final hk = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 8));
  const weeks = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
  return '${hk.month}月${hk.day}日${weeks[hk.weekday - 1]}';
}

String greeting(String name, String role, [DateTime? now]) {
  final hour = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 8)).hour;
  final hello = hour < 11 ? '早晨' : hour < 18 ? '你好' : '晚上好';
  if (role == 'caregiver') return name.isEmpty ? '$hello，照顧者模式' : '$hello，你正在幫 $name 揀餐';
  return '$hello，${name.isEmpty ? '朋友' : name}';
}

String mapsUrl(Place place) =>
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('${place.name} ${place.address}')}';

List<Review> reviewsFor(String placeId, List<Review> extra) => [
      ...extra.where((r) => r.placeId == placeId),
      ...seedReviews.where((r) => r.placeId == placeId),
    ];

String _named(List<Dish> dishes, DishFlag flag) {
  final names = [for (final d in dishes) if (d.flags.contains(flag)) d.name];
  if (names.isEmpty) return '';
  if (names.length <= 2) return names.join('、');
  return '${names.take(2).join('、')}等';
}

List<String> _unique(List<String> items) => items.toSet().toList();

ScoreResult scorePlace(Place place, List<ConditionId> conds, List<Review> reviews) {
  var score = 68;
  final good = <String>[];
  final watch = <String>[];
  final flags = {for (final d in place.dishes) ...d.flags};
  int tagCount(ReviewTag t) => reviews.where((r) => r.tags.contains(t)).length;
  bool has(PlaceTag t) => place.tags.contains(t);

  if (conds.isEmpty) {
    score = 58 + (place.rating * 4).round();
    good.add('未設定健康狀況，先按餐牌和街坊評價參考');
  }
  if (conds.contains(ConditionId.hypertension)) {
    if (has(PlaceTag.lowSalt)) {
      score += 10;
      good.add('餐牌有低鹽方向');
    } else if (tagCount(ReviewTag.lowSalt) > 0) {
      score += 6;
      good.add('街坊提到可以少鹽');
    }
    if (flags.contains(DishFlag.highSodium)) {
      final n = place.dishes.where((d) => d.flags.contains(DishFlag.highSodium)).length;
      score -= n >= 2 ? 22 : 12;
      watch.add('${_named(place.dishes, DishFlag.highSodium)}鈉偏高，血壓高要少選');
    } else {
      score += 4;
      good.add('餐牌未見明顯高鈉招牌');
    }
  }
  if (conds.contains(ConditionId.diabetes)) {
    if (flags.contains(DishFlag.highSugar)) {
      final heavy = place.cuisine.contains('糖水') ||
          place.dishes.where((d) => d.flags.contains(DishFlag.highSugar)).length >= 2;
      score -= heavy ? 26 : 12;
      watch.add('${_named(place.dishes, DishFlag.highSugar)}糖分較高');
    } else {
      score += 8;
      good.add('少甜品糖水，對血糖較友好');
    }
    if (has(PlaceTag.smallPortion)) {
      score += 4;
      good.add('有小份，方便控制主食');
    }
  }
  if (conds.contains(ConditionId.dysphagia)) {
    if (has(PlaceTag.soft) || flags.contains(DishFlag.soft)) {
      score += 14;
      good.add('有粥、蒸蛋或嫩豆腐等軟質地');
    } else {
      score -= 20;
      watch.add('軟餐選擇不明顯，吞嚥困難要再問店員');
    }
    if (flags.contains(DishFlag.hardTexture) || flags.contains(DishFlag.fried)) {
      score -= 8;
      watch.add('有脆炸或硬身食品，要注意');
    }
  }
  if (conds.contains(ConditionId.kidney)) {
    if (flags.contains(DishFlag.highSodium) || flags.contains(DishFlag.highPotassium)) {
      score -= 12;
      watch.add('湯和醬可能鈉或鉀偏高，腎病宜再問店員');
    }
    if (has(PlaceTag.lowSalt)) {
      score += 8;
      good.add('低鹽方向較貼近一般腎病飲食原則');
    }
  }
  if (conds.contains(ConditionId.heart)) {
    if (flags.contains(DishFlag.fried) || flags.contains(DishFlag.highSodium)) {
      score -= 12;
      watch.add('油炸或高鹽菜式對心臟負擔較大');
    } else {
      score += 6;
      good.add('以蒸煮為主，對心臟較輕');
    }
  }
  if (conds.contains(ConditionId.gout)) {
    if (flags.contains(DishFlag.highPurine)) {
      score -= 16;
      final named = _named(place.dishes, DishFlag.highPurine);
      watch.add('${named.isEmpty ? '部分湯品' : named}普林偏高，痛風期要避開');
    } else {
      score += 5;
      good.add('未見明顯高普林招牌');
    }
  }
  final positive = tagCount(ReviewTag.lowSalt) +
      tagCount(ReviewTag.soft) +
      tagCount(ReviewTag.lowSugar) +
      tagCount(ReviewTag.smallPortion) +
      tagCount(ReviewTag.easySwallow);
  if (positive >= 3) {
    score += 4;
    good.add('街坊營養評價偏正面');
  }
  score = score.clamp(18, 96);
  final label = score >= 85 ? '非常適合' : score >= 70 ? '大致適合' : score >= 50 ? '要揀餸' : '建議謹慎';
  return ScoreResult(score, label, _unique(good).take(3).toList(), _unique(watch).take(3).toList());
}

CommunityScore? communityNutrition(List<Review> reviews) {
  if (reviews.isEmpty) return null;
  final points = [for (final r in reviews) r.tags.isEmpty ? 32 : (40 + r.tags.length * 18).clamp(0, 96)];
  final score = (points.reduce((a, b) => a + b) / points.length).round();
  return CommunityScore(score, reviews.length);
}

List<Ranked> rankPlaces(List<ConditionId> conds, List<Review> extra) {
  return [
    for (final place in places)
      Ranked(
        place,
        scorePlace(place, conds, reviewsFor(place.id, extra)),
        reviewsFor(place.id, extra),
        communityNutrition(reviewsFor(place.id, extra)),
      ),
  ];
}

({List<Dish> pick, List<Dish> avoid}) splitDishes(Place place, List<ConditionId> conds) {
  final pick = <Dish>[];
  final avoid = <Dish>[];
  for (final dish in place.dishes) {
    final bad = (conds.contains(ConditionId.hypertension) && dish.flags.contains(DishFlag.highSodium)) ||
        (conds.contains(ConditionId.diabetes) && dish.flags.contains(DishFlag.highSugar)) ||
        (conds.contains(ConditionId.dysphagia) &&
            (dish.flags.contains(DishFlag.hardTexture) || dish.flags.contains(DishFlag.fried))) ||
        (conds.contains(ConditionId.kidney) &&
            (dish.flags.contains(DishFlag.highSodium) || dish.flags.contains(DishFlag.highPotassium))) ||
        (conds.contains(ConditionId.heart) &&
            (dish.flags.contains(DishFlag.fried) || dish.flags.contains(DishFlag.highSodium))) ||
        (conds.contains(ConditionId.gout) && dish.flags.contains(DishFlag.highPurine));
    if (conds.isNotEmpty && bad) {
      avoid.add(dish);
    } else {
      pick.add(dish);
    }
  }
  return (pick: pick, avoid: avoid);
}

bool passesDietIntent(Place place, DietIntent? intent) {
  if (intent != DietIntent.lowSugar) return true;
  final sugary = place.dishes.where((d) => d.flags.contains(DishFlag.highSugar)).length;
  return sugary < 2 && !place.cuisine.contains('糖水');
}

String summaryText(Place place, ScoreResult result, String name) {
  final who = name.isEmpty ? '你' : name;
  final good = result.good.isEmpty ? '' : '${result.good.first}。';
  final watch = result.watch.isEmpty ? '' : '留意：${result.watch.first}。';
  return '$who去${place.name}，適合度${result.score}分，${result.label}。$good$watch這是生活提示，不是醫療建議。';
}

({String query, List<PlaceTag> tags, DietIntent? intent, String reply}) interpretSpeech(String text) {
  final tags = <PlaceTag>[];
  DietIntent? intent;
  var query = '';
  if (RegExp(r'低鹽|少鹽|高血壓|血壓').hasMatch(text)) tags.add(PlaceTag.lowSalt);
  if (RegExp(r'軟|粥|吞嚥|易吞|蒸蛋').hasMatch(text)) tags.add(PlaceTag.soft);
  if (RegExp(r'小份|份量').hasMatch(text)) tags.add(PlaceTag.smallPortion);
  if (text.contains('素')) tags.add(PlaceTag.vegetarian);
  if (RegExp(r'外賣|打包').hasMatch(text)) tags.add(PlaceTag.takeout);
  if (RegExp(r'糖|甜|糖尿').hasMatch(text)) intent = DietIntent.lowSugar;
  final food = RegExp(r'魚湯|米線|海南雞|雞|糖水|蒸|茶餐廳|粥').firstMatch(text);
  if (food != null) query = food.group(0)! == '雞' ? '雞' : food.group(0)!;
  final hit = tags.isNotEmpty || intent != null || query.isNotEmpty;
  return (
    query: query,
    tags: tags,
    intent: intent,
    reply: hit ? '幫你搵緊適合嘅選擇。' : '我未聽清楚條件，先顯示全部附近餐廳。',
  );
}
