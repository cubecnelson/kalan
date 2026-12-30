import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'model.dart';
import 'social.dart';
import 'speak.dart';
import 'state.dart';

const paper = Color(0xFFFFF6EC);
const card = Color(0xFFFFFDFB);
const ink = Color(0xFF2C241C);
const muted = Color(0xFF5E5146);
const line = Color(0xFFEAD9C8);
const primary = Color(0xFFFF7A00);
const primarySoft = Color(0xFFFFE4CC);
const leaf = Color(0xFF1D6B45);
const leafSoft = Color(0xFFE4F3EA);
const sans = 'Noto Sans TC';
const display = 'Fraunces';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Keep semantics on so the web preview exposes real text (and screen readers work).
  SemanticsBinding.instance.ensureSemantics();
  runApp(const KalanRoot());
}

class KalanRoot extends StatefulWidget {
  const KalanRoot({super.key});
  @override
  State<KalanRoot> createState() => _KalanRootState();
}

class _KalanRootState extends State<KalanRoot> {
  final state = KalanState();

  @override
  void initState() {
    super.initState();
    state.load();
  }

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paper,
      colorScheme: const ColorScheme.light(
        primary: primary,
        onPrimary: ink,
        secondary: leaf,
        onSecondary: paper,
        surface: card,
        onSurface: ink,
      ),
    );
    final text = base.textTheme.apply(fontFamily: sans, bodyColor: ink, displayColor: ink);
    return MaterialApp(
      title: 'Kalan · 長壽花',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: text,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: ink,
            minimumSize: const Size.fromHeight(52),
            textStyle: const TextStyle(fontFamily: sans, fontSize: 18, fontWeight: FontWeight.w700),
            shape: const StadiumBorder(),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: line),
            textStyle: const TextStyle(fontFamily: sans, fontSize: 17, fontWeight: FontWeight.w700),
            shape: const StadiumBorder(),
            backgroundColor: card,
          ),
        ),
      ),
      home: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          if (!state.ready) {
            return const Scaffold(body: Center(child: Mark(size: 72)));
          }
          final scale = state.textScale == 'xl' ? 1.16 : state.textScale == 'md' ? 0.92 : 1.0;
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: KalanShell(state: state),
          );
        },
      ),
    );
  }
}

class KalanShell extends StatelessWidget {
  const KalanShell({super.key, required this.state});
  final KalanState state;

  @override
  Widget build(BuildContext context) {
    if (state.consentedAt == null || state.view == 'onboard') {
      return OnboardScreen(state: state);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 960;
        final current = (state.view == 'place' || state.view == 'review') ? state.returnTo : state.view;
        return Scaffold(
          body: Row(
            children: [
              if (wide) SideRail(state: state, current: current),
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Stack(
                    children: [
                      KeyedSubtree(
                        key: ValueKey('${state.view}-${state.selectedId}'),
                        child: _body(),
                      ),
                      if (state.voiceOpen) VoiceSheet(state: state),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: wide ? null : _bar(current),
        );
      },
    );
  }

  Widget _body() {
    return switch (state.view) {
      'search' => SearchScreen(state: state),
      'friends' => FriendsScreen(state: state),
      'place' => PlaceScreen(state: state),
      'review' => ReviewScreen(state: state),
      'profile' => ProfileScreen(state: state),
      _ => HomeScreen(state: state),
    };
  }

  Widget _bar(String current) {
    return NavigationBar(
      height: 72,
      backgroundColor: card,
      indicatorColor: primarySoft,
      selectedIndex: switch (current) {
        'search' => 1,
        'friends' => 2,
        'profile' => 4,
        _ => 0,
      },
      onDestinationSelected: (i) {
        if (i == 3) {
          state.setVoice(true);
        } else {
          state.setView(switch (i) {
            1 => 'search',
            2 => 'friends',
            4 => 'profile',
            _ => 'home',
          });
        }
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首頁'),
        NavigationDestination(icon: Icon(Icons.search), label: '附近'),
        NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: '朋友'),
        NavigationDestination(icon: Icon(Icons.mic_none), selectedIcon: Icon(Icons.mic), label: '講嘢'),
        NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: '我的'),
      ],
    );
  }
}

class SideRail extends StatelessWidget {
  const SideRail({super.key, required this.state, required this.current});
  final KalanState state;
  final String current;

  @override
  Widget build(BuildContext context) {
    Widget item(String id, IconData icon, String label) {
      final active = id != 'voice' && current == id;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextButton(
          onPressed: () => id == 'voice' ? state.setVoice(true) : state.setView(id),
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            backgroundColor: active ? primarySoft : Colors.transparent,
            foregroundColor: ink,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Row(children: [Icon(icon), const SizedBox(width: 10), Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))]),
        ),
      );
    }

    return Container(
      width: 280,
      color: card,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandLockup(),
          const SizedBox(height: 12),
          const Text('將軍澳示範 · 銀髮飲食', style: TextStyle(color: muted)),
          const SizedBox(height: 28),
          item('home', Icons.home_outlined, '首頁'),
          item('search', Icons.search, '附近'),
          item('friends', Icons.people_outline, '朋友'),
          item('voice', Icons.mic_none, '講嘢'),
          item('profile', Icons.person_outline, '我的'),
          const Spacer(),
          const Disclaimer(),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});
  final KalanState state;

  @override
  Widget build(BuildContext context) {
    final tips = guidanceTips(state.conditionIds);
    final top = [...state.ranked()]..sort((a, b) => b.score.score.compareTo(a.score.score));
    final shown = top.take(3).toList();
    final wide = MediaQuery.sizeOf(context).width >= 960;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        if (!wide) const Align(alignment: Alignment.centerLeft, child: BrandLockup()),
        if (state.showBanner) ...[
          const SizedBox(height: 16),
          KCard(
            child: Row(
              children: [
                const Expanded(child: Text('示範檔案可在「我的」修改。餐廳是將軍澳示例，不是即時搜尋結果。')),
                IconButton(onPressed: state.dismissBanner, icon: const Icon(Icons.close), tooltip: '關閉提示'),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Text('${formatZhToday()} · 將軍澳', style: const TextStyle(color: muted)),
        const SizedBox(height: 4),
        Text(greeting(state.displayName, state.role), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.25)),
        const SizedBox(height: 8),
        Text(state.conditionIds.isEmpty ? '未設定健康狀況。到「我的」加上之後，適合度會跟著變。' : '今日留心：${state.conditionIds.map(conditionLabel).join('、')}'),
        const SizedBox(height: 16),
        KCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 6, height: 120, decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(99))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('今日方向', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    for (final tip in tips) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(tip)),
                    const Disclaimer(),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => state.setVoice(true),
          icon: const Icon(Icons.mic),
          label: const Text('用廣東話講你想食咩'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _share(context, state, tips, shown),
          icon: const Icon(Icons.ios_share),
          label: const Text('把今日提示交給家人'),
        ),
        const SizedBox(height: 22),
        const Text('好友推介', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(state.tasteLine(), style: const TextStyle(color: muted)),
        const SizedBox(height: 10),
        if (state.suggestions().isEmpty)
          const KCard(child: Text('好友未有適合你的分享。到「朋友」加人或分享一款菜。'))
        else
          for (final pick in state.suggestions().take(2))
            Padding(padding: const EdgeInsets.only(bottom: 12), child: SuggestionCard(state: state, pick: pick)),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(child: Text('附近較適合', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
            TextButton(onPressed: () => state.setView('search'), child: const Text('看全部', style: TextStyle(color: ink, fontWeight: FontWeight.w700))),
          ],
        ),
        for (final item in shown) Padding(padding: const EdgeInsets.only(bottom: 12), child: PlaceCard(state: state, item: item)),
      ],
    );
  }

  Future<void> _share(BuildContext context, KalanState state, List<String> tips, List<Ranked> shown) async {
    final text = [
      'Kalan 飲食提示',
      if (state.displayName.isNotEmpty) '對象：${state.displayName}',
      state.conditionIds.isEmpty ? '未設定健康狀況' : '狀況：${state.conditionIds.map(conditionLabel).join('、')}',
      '今日：',
      for (final tip in tips) '· $tip',
      '附近較適合：',
      for (var i = 0; i < shown.length; i++) '${i + 1}. ${shown[i].place.name}（${shown[i].score.score}，${shown[i].place.area}）',
      '以上只供生活參考，不是醫療建議。',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: card,
        title: const Text('已複製，可貼給家人'),
        content: SingleChildScrollView(child: Text(text)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('關閉', style: TextStyle(color: ink)))],
      ),
    );
  }
}

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, required this.state});
  final KalanState state;

  @override
  Widget build(BuildContext context) {
    final list = state.filtered();
    final filtering = state.query.trim().isNotEmpty || state.activeTags.isNotEmpty || state.intent != null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const Text('附近餐廳', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        const Text('將軍澳示範範圍 · 適合度跟你的狀況計算', style: TextStyle(color: muted)),
        const SizedBox(height: 14),
        QueryField(state: state),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tag in PlaceTag.values)
              KChip(label: placeTagLabel[tag]!, selected: state.activeTags.contains(tag), onTap: () => state.toggleTag(tag)),
            if (state.intent == DietIntent.lowSugar) const KChip(label: '少糖', selected: true, onTap: null),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('${list.length} 間符合', style: const TextStyle(color: muted)),
            KChip(label: '適合度', selected: state.sort == 'score', onTap: () => state.setSort('score')),
            KChip(label: '距離', selected: state.sort == 'distance', onTap: () => state.setSort('distance')),
            if (filtering) TextButton(onPressed: state.clearFilters, child: const Text('清除條件', style: TextStyle(color: ink, fontWeight: FontWeight.w700))),
            TextButton.icon(onPressed: () => state.setVoice(true), icon: const Icon(Icons.mic, color: ink), label: const Text('用講的', style: TextStyle(color: ink, fontWeight: FontWeight.w700))),
          ],
        ),
        if (state.lastVoice != null) ...[
          const SizedBox(height: 12),
          KCard(child: Text('你講：${state.lastVoice}', style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
        const SizedBox(height: 12),
        if (list.isEmpty)
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('沒有符合的餐廳', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('放寬條件，或改用廣東話再講一次。', style: TextStyle(color: muted)),
                const SizedBox(height: 12),
                FilledButton(onPressed: state.clearFilters, child: const Text('清除條件')),
              ],
            ),
          )
        else
          for (final item in list) Padding(padding: const EdgeInsets.only(bottom: 12), child: PlaceCard(state: state, item: item)),
      ],
    );
  }
}

class PlaceScreen extends StatefulWidget {
  const PlaceScreen({super.key, required this.state});
  final KalanState state;
  @override
  State<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends State<PlaceScreen> {
  @override
  void initState() {
    super.initState();
    final flash = widget.state.flash;
    if (flash != null) {
      Future<void>.delayed(const Duration(milliseconds: 3600), () {
        if (mounted) widget.state.setFlash(null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final item = _find(state);
    if (item == null) {
      return Center(child: TextButton(onPressed: state.goBack, child: const Text('返回')));
    }
    final place = item.place;
    final score = item.score;
    final dishes = splitDishes(place, state.conditionIds);
    final saved = state.favourites.contains(place.id);
    final open = isOpen(place);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(onPressed: state.goBack, icon: const Icon(Icons.chevron_left, color: ink), label: const Text('返回', style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 17))),
        ),
        if (state.flash != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: KCard(color: leafSoft, child: Text(state.flash!, style: const TextStyle(color: leaf, fontWeight: FontWeight.w700))),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Monogram(place.mark),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.2)),
                  Text('${place.area} · 約 ${walkMinutes(place.distanceM)} 分鐘 · ${formatDistance(place.distanceM)}', style: const TextStyle(color: muted)),
                ],
              ),
            ),
            ScoreBadge(score: score.score, label: score.label),
          ],
        ),
        const SizedBox(height: 12),
        Text(place.blurb),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: KCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('參考評分', style: TextStyle(color: muted, fontSize: 14)), Text('${place.rating.toStringAsFixed(1)} · ${place.reviewCount} 則', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))]))),
            const SizedBox(width: 10),
            Expanded(child: KCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('街坊營養', style: TextStyle(color: muted, fontSize: 14)), Text(item.community == null ? '未有評價' : '${item.community!.score} · ${item.community!.count} 則', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))]))),
          ],
        ),
        const SizedBox(height: 10),
        Text.rich(TextSpan(children: [
          TextSpan(text: open ? '營業中' : '未開門', style: TextStyle(fontWeight: FontWeight.w700, color: open ? leaf : muted)),
          TextSpan(text: ' · ${place.hours} · ${place.price}', style: const TextStyle(color: muted)),
        ])),
        Text(place.address, style: const TextStyle(color: muted)),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => launchUrl(Uri.parse(mapsUrl(place)), webOnlyWindowName: '_blank'),
          icon: const Icon(Icons.place_outlined),
          label: const Text('在 Google 地圖打開'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => state.toggleFav(place.id),
          icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
          label: Text(saved ? '已收藏' : '收藏'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => showShareDish(context, state, place),
          icon: const Icon(Icons.photo_outlined),
          label: const Text('分享菜式相片描述'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => speak(summaryText(place, score, state.displayName)),
          icon: const Icon(Icons.volume_up_outlined),
          label: const Text('朗讀摘要'),
        ),
        const SizedBox(height: 16),
        KCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('為什麼是 ${score.score} 分', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              for (final line in score.good) Padding(padding: const EdgeInsets.only(top: 8), child: Text('適合：$line')),
              for (final line in score.watch) Padding(padding: const EdgeInsets.only(top: 8), child: Text('留意：$line')),
              const SizedBox(height: 8),
              const Text('按你選擇的健康狀況、餐牌特點和街坊營養評價估算，只供參考，不是臨床評估。', style: TextStyle(color: muted)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('建議先看', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        for (final dish in dishes.pick) DishTile(dish: dish),
        if (dishes.avoid.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('你的狀況要少選', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          for (final dish in dishes.avoid) DishTile(dish: dish, flags: false),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(child: Text('街坊營養評價', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
            TextButton(onPressed: state.openReview, child: const Text('寫評價', style: TextStyle(color: ink, fontWeight: FontWeight.w700))),
          ],
        ),
        KCard(
          child: Column(
            children: [
              if (item.reviews.isEmpty) const Text('未有評價。你可以做第一個。'),
              for (final review in item.reviews) ...[
                Row(
                  children: [
                    Expanded(child: Text(review.author, style: const TextStyle(fontWeight: FontWeight.w700))),
                    Text(formatZhDate(review.createdAt), style: const TextStyle(color: muted, fontSize: 14)),
                  ],
                ),
                if (review.tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in review.tags) Tag(reviewTagLabel[tag]!)]),
                  ),
                Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(top: 6, bottom: 12), child: Text(review.text))),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text('評價由街坊和照顧者撰寫，未經營養師核實。', style: TextStyle(color: muted, fontSize: 14)),
        const SizedBox(height: 8),
        const Disclaimer(),
      ],
    );
  }
}

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.state});
  final KalanState state;
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final tags = <ReviewTag>{};
  final text = TextEditingController();
  String error = '';

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final place = _place(state.selectedId);
    if (place == null) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: state.goBack, icon: const Icon(Icons.chevron_left, color: ink), label: const Text('返回', style: TextStyle(color: ink, fontWeight: FontWeight.w700)))),
        const Text('寫營養評價', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        Text('${place.name} · 講適合程度，不是打星星', style: const TextStyle(color: muted)),
        const SizedBox(height: 14),
        const Text('這餐點樣？可多選', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tag in ReviewTag.values)
              KChip(
                label: reviewTagLabel[tag]!,
                selected: tags.contains(tag),
                onTap: () => setState(() => tags.contains(tag) ? tags.remove(tag) : tags.add(tag)),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const Text('想補充的話', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(controller: text, minLines: 4, maxLines: 6, maxLength: 280, decoration: _field('例如：白粥OK，醬汁請另外上。')),
        if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: KCard(color: primarySoft, child: Text(error))),
        FilledButton(
          onPressed: () {
            if (tags.isEmpty && text.text.trim().length < 4) {
              setState(() => error = '請至少選一個標籤，或寫一句你的觀察。');
              return;
            }
            final author = state.displayName.isEmpty
                ? (state.role == 'caregiver' ? '照顧者' : '街坊')
                : (state.role == 'caregiver' ? '${state.displayName}的照顧者' : state.displayName);
            state.addReview(Review(
              id: 'rev-${DateTime.now().millisecondsSinceEpoch}',
              placeId: place.id,
              author: author,
              tags: tags.toList(),
              text: text.text.trim().isEmpty ? '（只選了標籤）' : text.text.trim(),
              createdAt: DateTime.now().toIso8601String(),
            ));
          },
          child: const Text('送出評價'),
        ),
        const SizedBox(height: 8),
        const Text('示範版只存在這部裝置，不會公開到其他用戶。', style: TextStyle(color: muted, fontSize: 14)),
      ],
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.state});
  final KalanState state;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String phase = 'idle';
  bool confirmClear = false;
  late final TextEditingController name;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.state.displayName);
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final saved = state.ranked().where((r) => state.favourites.contains(r.place.id)).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const Text('我的檔案', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        const Text('只存在這部裝置。改狀況後，餐廳適合度會即時更新。', style: TextStyle(color: muted)),
        const SizedBox(height: 16),
        KCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('化驗摘要 · 示範擷取', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('正式版會用相片或 PDF。這裡用一份示例報告。', style: TextStyle(color: muted)),
              const SizedBox(height: 8),
              for (final row in const [('血壓', '148/86'), ('空腹血糖', '7.8 mmol/L'), ('eGFR', '52')])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [Text(row.$1), const Spacer(), Text(row.$2, style: const TextStyle(fontWeight: FontWeight.w700))]),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: phase == 'reading'
                    ? null
                    : () async {
                        setState(() => phase = 'reading');
                        await Future<void>.delayed(const Duration(milliseconds: 900));
                        if (!mounted) return;
                        state.applyOcr();
                        setState(() => phase = 'done');
                      },
                child: Text(phase == 'reading' ? '正在讀取…' : '擷取並加入我的狀況'),
              ),
              if (phase == 'done') const Padding(padding: EdgeInsets.only(top: 10), child: Text('已加入高血壓、糖尿病、腎病。請再與醫生核對，這不是診斷。', style: TextStyle(fontWeight: FontWeight.w700))),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('誰在用餐', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: KChoice(label: '自己用餐', selected: state.role == 'self', onTap: () => state.updateProfile(nextRole: 'self'))),
            const SizedBox(width: 10),
            Expanded(child: KChoice(label: '我是照顧者', selected: state.role == 'caregiver', onTap: () => state.updateProfile(nextRole: 'caregiver'))),
          ],
        ),
        const SizedBox(height: 10),
        Text(state.role == 'caregiver' ? '家人的稱呼' : '你的稱呼', style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: name,
          maxLength: 20,
          decoration: _field(''),
          onChanged: (v) => state.updateProfile(name: v),
        ),
        const Text('健康狀況', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in conditions)
              SizedBox(
                width: 160,
                child: KChoice(
                  label: c.label,
                  hint: c.hint,
                  selected: state.conditionIds.contains(c.id),
                  onTap: () => state.toggleCondition(c.id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text('目前：${state.conditionIds.isEmpty ? '未選擇' : state.conditionIds.map(conditionLabel).join('、')}', style: const TextStyle(color: muted)),
        const SizedBox(height: 16),
        const Text('文字大小', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final s in const [('md', '標準'), ('lg', '大'), ('xl', '特大')]) ...[
              Expanded(child: KChoice(label: s.$2, selected: state.textScale == s.$1, onTap: () => state.updateProfile(scale: s.$1))),
              if (s.$1 != 'xl') const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 16),
        const Text('收藏', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (saved.isEmpty) const Text('尚未收藏。在餐廳頁按「收藏」。', style: TextStyle(color: muted)),
        for (final item in saved) Padding(padding: const EdgeInsets.only(bottom: 10), child: PlaceCard(state: state, item: item)),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: state.resetDemo, child: const Text('恢復示範檔案')),
        const SizedBox(height: 8),
        confirmClear
            ? FilledButton(
                style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: paper),
                onPressed: state.startBlank,
                child: const Text('確定清除並重新開始', style: TextStyle(color: paper)),
              )
            : OutlinedButton(onPressed: () => setState(() => confirmClear = true), child: const Text('清除本機資料並重新開始')),
        const SizedBox(height: 12),
        const Disclaimer(),
      ],
    );
  }
}

class OnboardScreen extends StatefulWidget {
  const OnboardScreen({super.key, required this.state});
  final KalanState state;
  @override
  State<OnboardScreen> createState() => _OnboardScreenState();
}

class _OnboardScreenState extends State<OnboardScreen> {
  final name = TextEditingController();
  String role = 'self';
  final ids = <ConditionId>{};
  bool consent = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            const BrandLockup(large: true),
            const SizedBox(height: 18),
            const Text('陪你揀一頓更安心的餐', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('為香港長者和照顧者而設。先告訴我們用餐的人，以及需要留心的狀況。', style: TextStyle(color: muted)),
            const SizedBox(height: 16),
            const Text('你是？', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: KChoice(label: '自己用餐', selected: role == 'self', onTap: () => setState(() => role = 'self'))),
                const SizedBox(width: 10),
                Expanded(child: KChoice(label: '我是照顧者', selected: role == 'caregiver', onTap: () => setState(() => role = 'caregiver'))),
              ],
            ),
            const SizedBox(height: 14),
            Text(role == 'caregiver' ? '家人的稱呼' : '你的稱呼', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(controller: name, maxLength: 20, decoration: _field('例如：陳淑芬')),
            const Text('健康狀況，可多選', style: TextStyle(fontWeight: FontWeight.w700)),
            const Text('可以稍後再改。只用於飲食提示，留在這部裝置。', style: TextStyle(color: muted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in conditions)
                  SizedBox(
                    width: 160,
                    child: KChoice(
                      label: c.label,
                      hint: c.hint,
                      selected: ids.contains(c.id),
                      onTap: () => setState(() => ids.contains(c.id) ? ids.remove(c.id) : ids.add(c.id)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            KCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(value: consent, activeColor: primary, onChanged: (v) => setState(() => consent = v ?? false)),
                  const Expanded(child: Text('我同意用這些狀況產生飲食提示。示範版不會上傳，可隨時清除。這不是醫療同意書。')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: consent ? () => widget.state.completeOnboard(name: name.text, nextRole: role, ids: ids.toList()) : null,
              child: const Text('同意並開始'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: widget.state.resetDemo, child: const Text('改用示範檔案')),
            const SizedBox(height: 12),
            const Disclaimer(),
          ],
        ),
      ),
    );
  }
}

class VoiceSheet extends StatefulWidget {
  const VoiceSheet({super.key, required this.state});
  final KalanState state;
  @override
  State<VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<VoiceSheet> {
  final typed = TextEditingController();

  @override
  void dispose() {
    typed.dispose();
    super.dispose();
  }

  void _apply(String said, String reply, String query, List<PlaceTag> tags, DietIntent? intent) {
    widget.state.applyVoice(said: said, q: query, tags: tags, nextDietIntent: intent);
    speak(reply);
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.88;
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => widget.state.setVoice(false),
        child: Material(
          color: ink.withValues(alpha: 0.4),
          child: SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  margin: const EdgeInsets.all(12),
                  constraints: BoxConstraints(maxHeight: maxH),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(24), border: Border.all(color: line)),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Mark(size: 44),
                            const SizedBox(width: 10),
                            const Expanded(child: Text('講你想食咩', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700))),
                            IconButton(onPressed: () => widget.state.setVoice(false), icon: const Icon(Icons.close), tooltip: '關閉'),
                          ],
                        ),
                        const Text('廣東話。可以打一句，或者點下面的句子。', style: TextStyle(color: muted)),
                        const SizedBox(height: 10),
                        TextField(controller: typed, decoration: _field('例如：附近有冇低鹽')),
                        FilledButton(
                          onPressed: () {
                            final said = typed.text.trim();
                            if (said.isEmpty) return;
                            final parsed = interpretSpeech(said);
                            _apply(said, parsed.reply, parsed.query, parsed.tags, parsed.intent);
                          },
                          child: const Text('用這句去搵'),
                        ),
                        const SizedBox(height: 8),
                        for (final phrase in voicePhrases) ...[
                          KChoice(
                            label: phrase.text,
                            selected: false,
                            onTap: () => _apply(phrase.text, phrase.reply, '', phrase.tags, phrase.intent),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.large = false});
  final bool large;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Mark(size: large ? 56 : 48),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kalan', style: TextStyle(fontFamily: display, fontSize: large ? 32 : 26, fontWeight: FontWeight.w600, color: ink, height: 1)),
            const Text('長壽花 · 飲食夥伴', style: TextStyle(color: muted, fontSize: 13)),
          ],
        ),
      ],
    );
  }
}

class Mark extends StatelessWidget {
  const Mark({super.key, this.size = 48});
  final double size;
  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _MarkPainter());
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 32;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(8 * s)),
      Paint()..color = primary,
    );
    final petal = Paint()..color = paper;
    for (final c in const [Offset(16, 9.2), Offset(22.8, 16), Offset(16, 22.8), Offset(9.2, 16)]) {
      canvas.drawCircle(Offset(c.dx * s, c.dy * s), 4.15 * s, petal);
    }
    canvas.drawCircle(Offset(16 * s, 16 * s), 2.35 * s, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.state, required this.item});
  final KalanState state;
  final Ranked item;
  @override
  Widget build(BuildContext context) {
    final place = item.place;
    final note = item.score.watch.isNotEmpty ? item.score.watch.first : (item.score.good.isNotEmpty ? item.score.good.first : '');
    return Material(
      color: card,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => state.openPlace(place.id),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: line)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Monogram(place.mark),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(place.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                        ScoreBadge(score: item.score.score, label: item.score.label),
                      ],
                    ),
                    Text('${place.area} · ${place.cuisine}', style: const TextStyle(color: muted)),
                    if (note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(note)),
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in place.tags) Tag(placeTagLabel[tag]!)]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScoreBadge extends StatelessWidget {
  const ScoreBadge({super.key, required this.score, required this.label});
  final int score;
  final String label;
  @override
  Widget build(BuildContext context) {
    final good = score >= 85;
    final low = score < 50;
    return Container(
      constraints: const BoxConstraints(minWidth: 72),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: good ? leafSoft : low ? ink : primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text('$score', style: TextStyle(fontFamily: display, fontSize: 20, fontWeight: FontWeight.w600, color: good ? leaf : low ? paper : ink)),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: good ? leaf : low ? paper : ink)),
        ],
      ),
    );
  }
}

class Monogram extends StatelessWidget {
  const Monogram(this.char, {super.key});
  final String char;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: primarySoft, borderRadius: BorderRadius.circular(16)),
      child: Text(char, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
    );
  }
}

class KCard extends StatelessWidget {
  const KCard({super.key, required this.child, this.color = card});
  final Widget child;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22), border: Border.all(color: line)),
      child: child,
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: primarySoft, borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
    );
  }
}

class KChip extends StatelessWidget {
  const KChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ink : card,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: selected ? ink : line)),
          child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? paper : ink)),
        ),
      ),
    );
  }
}

class KChoice extends StatelessWidget {
  const KChoice({super.key, required this.label, required this.selected, required this.onTap, this.hint});
  final String label;
  final String? hint;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ink : card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: selected ? ink : line)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? paper : ink)),
              if (hint != null) Text(hint!, style: TextStyle(fontSize: 13, color: selected ? primarySoft : muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class DishTile extends StatelessWidget {
  const DishTile({super.key, required this.dish, this.flags = true});
  final Dish dish;
  final bool flags;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: KCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dish.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(dish.note, style: const TextStyle(color: muted)),
            if (flags && dish.flags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(spacing: 6, children: [for (final f in dish.flags) Tag(flagLabel[f]!)]),
              ),
          ],
        ),
      ),
    );
  }
}

class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key});
  @override
  Widget build(BuildContext context) {
    return const Text(
      'Kalan 是健康生活小幫手，不是醫療器材，亦不能取代醫生或註冊營養師的意見。',
      style: TextStyle(color: muted, fontSize: 13, height: 1.45),
    );
  }
}

class QueryField extends StatefulWidget {
  const QueryField({super.key, required this.state});
  final KalanState state;
  @override
  State<QueryField> createState() => _QueryFieldState();
}

class _QueryFieldState extends State<QueryField> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.state.query);
  }

  @override
  void didUpdateWidget(covariant QueryField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.query != controller.text) {
      controller.value = TextEditingValue(
        text: widget.state.query,
        selection: TextSelection.collapsed(offset: widget.state.query.length),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: widget.state.setQuery,
      decoration: _field('搜尋粥、蒸、坑口、素食').copyWith(prefixIcon: const Icon(Icons.search)),
    );
  }
}

Ranked? _find(KalanState state) {
  for (final item in state.ranked()) {
    if (item.place.id == state.selectedId) return item;
  }
  return null;
}

Place? _place(String? id) {
  for (final place in places) {
    if (place.id == id) return place;
  }
  return null;
}

InputDecoration _field(String hint) {
  return InputDecoration(
    hintText: hint.isEmpty ? null : hint,
    filled: true,
    fillColor: card,
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: primary, width: 2)),
  );
}

class SuggestionCard extends StatelessWidget {
  const SuggestionCard({super.key, required this.state, required this.pick});
  final KalanState state;
  final Suggestion pick;

  @override
  Widget build(BuildContext context) {
    return KCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(pick.ranked.place.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(pick.reason),
          const SizedBox(height: 10),
          FilledButton(onPressed: () => state.openPlace(pick.ranked.place.id), child: const Text('看這間')),
        ],
      ),
    );
  }
}

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key, required this.state});
  final KalanState state;
  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final name = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pending = state.friends.where((friend) => friend.status == FriendStatus.pending).toList();
    final accepted = state.friends.where((friend) => friend.status == FriendStatus.accepted).toList();
    final allowed = {for (final friend in accepted) friend.id, 'me'};
    final feed = state.posts.where((post) => allowed.contains(post.authorId)).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const Text('朋友', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        const Text('只給好友看。分享的是菜式相片描述，不是公開廣場。', style: TextStyle(color: muted)),
        const SizedBox(height: 12),
        KCard(child: Text(state.tasteLine())),
        const SizedBox(height: 12),
        TextField(controller: name, decoration: _field('好友名字')),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            state.addFriend(name.text);
            name.clear();
          },
          child: const Text('加好友'),
        ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text('好友請求', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          for (final friend in pending)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: KCard(
                child: Row(
                  children: [
                    Expanded(child: Text('${friend.name} · ${friend.note}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                    TextButton(onPressed: () => state.acceptFriend(friend.id), child: const Text('接受', style: TextStyle(color: ink, fontWeight: FontWeight.w700))),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 18),
        const Text('好友', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (accepted.isEmpty)
          const KCard(child: Text('未有好友。'))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final friend in accepted) Tag('${friend.name} · ${friend.note}')],
          ),
        const SizedBox(height: 18),
        const Text('動態', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (feed.isEmpty)
          const KCard(child: Text('未有分享。'))
        else
          for (final post in feed) Padding(padding: const EdgeInsets.only(bottom: 12), child: PostCard(state: state, post: post)),
        const SizedBox(height: 8),
        const Text('相片描述按餐牌旗標寫成，這個示範未接上 Vertex Gemini。', style: TextStyle(color: muted, fontSize: 14)),
      ],
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.state, required this.post});
  final KalanState state;
  final DishPost post;

  @override
  Widget build(BuildContext context) {
    final place = _place(post.placeId);
    return KCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${post.author} · ${place?.name ?? post.placeId}', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: primarySoft, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.dish, style: const TextStyle(fontFamily: display, fontSize: 22, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(post.description),
              ],
            ),
          ),
          if (post.caption.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(post.caption),
          ],
          const SizedBox(height: 8),
          TextButton(onPressed: place == null ? null : () => state.openPlace(place.id), child: const Text('看餐廳', style: TextStyle(color: ink, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

Future<void> showShareDish(BuildContext context, KalanState state, Place place) async {
  var index = 0;
  final caption = TextEditingController();
  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setLocal) {
        final dish = place.dishes[index];
        final description = describeDishPhoto(place, dish);
        return AlertDialog(
          backgroundColor: card,
          title: const Text('分享給好友'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(place.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < place.dishes.length; i++)
                      KChip(label: place.dishes[i].name, selected: i == index, onTap: () => setLocal(() => index = i)),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('相片描述', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(description),
                const SizedBox(height: 12),
                TextField(controller: caption, maxLength: 80, decoration: _field('想同好友講的一句')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消', style: TextStyle(color: ink))),
            FilledButton(
              onPressed: () {
                state.shareDish(place: place, dish: dish, caption: caption.text);
                Navigator.pop(context);
              },
              child: const Text('分享'),
            ),
          ],
        );
      },
    ),
  );
  caption.dispose();
}

