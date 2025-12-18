import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/base_menu_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/bi_kip_tab.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/clickable_components.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/constellation_skill_components.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/fate_component.dart'
    hide ConstellationSkillComponent;
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/manh_ghep_tab.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/title_with_background.dart';

enum TabType { manhGhep, biKip }

// ---------------- Tab Header Component ----------------
class TabHeaderComponent extends PositionComponent {
  final String title;
  final TabType tabType;
  final Color activeColor;
  final double width;
  final double height;
  final Function(TabType) onTap;

  final double tapAreaWidth;
  final double tapAreaHeight;
  final double tapAreaOffsetX;
  final double tapAreaOffsetY;

  bool _isActive;

  late TitleWithBackground _titleComponent;
  late ClickableRectArea _clickArea;

  TabHeaderComponent({
    required this.title,
    required this.tabType,
    required bool isActive,
    required this.onTap,
    required this.width,
    required this.height,
    required this.activeColor,
    required Vector2 position,
    double? tapAreaWidth,
    double? tapAreaHeight,
    this.tapAreaOffsetX = 0.0,
    this.tapAreaOffsetY = 0.0,
  }) : _isActive = isActive,
       tapAreaWidth = tapAreaWidth ?? width,
       tapAreaHeight = tapAreaHeight ?? height,
       super(position: position, size: Vector2(width, height));

  @override
  Future<void> onLoad() async {
    // Title component
    _titleComponent =
        TitleWithBackground(title: title, hostSize: Vector2(width, height))
          ..anchor = Anchor.center
          ..position = Vector2(width / 2, height / 2)
          ..scale = Vector2(0.9, 0.9);

    await add(_titleComponent);
    _updateVisibility();

    // Click area
    _clickArea = ClickableRectArea(
      size: Vector2(tapAreaWidth, tapAreaHeight),
      position: Vector2(tapAreaOffsetX, tapAreaOffsetY),
      onTap: () {
        print(
          '🔴 TAP on $title: tapArea=${tapAreaWidth}x$tapAreaHeight at offset=($tapAreaOffsetX, $tapAreaOffsetY)',
        );
        onTap(tabType);
      },
    )..anchor = Anchor.topLeft;
    await add(_clickArea);

    // ✅ DEBUG: Visualize title area (uncomment để debug)
    // add(
    //   RectangleComponent(
    //     size: Vector2(width, height),
    //     position: Vector2.zero(),
    //     paint: Paint()
    //       ..color = Colors.green.withOpacity(0.2)
    //       ..style = PaintingStyle.stroke
    //       ..strokeWidth = 1,
    //   )..anchor = Anchor.topLeft,
    // );

    // ✅ DEBUG: Visualize tap area (uncomment để debug)
    // add(
    //   RectangleComponent(
    //     size: Vector2(tapAreaWidth, tapAreaHeight),
    //     position: Vector2(tapAreaOffsetX, tapAreaOffsetY),
    //     paint: Paint()
    //       ..color = (tabType == TabType.manhGhep ? Colors.red : Colors.blue)
    //           .withOpacity(0.3)
    //       ..style = PaintingStyle.fill,
    //   )..anchor = Anchor.topLeft,
    // );
  }

  void setActive(bool active) {
    if (_isActive == active) return;
    _isActive = active;
    _updateVisibility();
  }

  void _updateVisibility() {
    _titleComponent.opacity = _isActive ? 1.0 : 0.2;
  }

  bool get isActive => _isActive;
}

// ---------------- ScrollableContentArea ----------------
class ScrollableContentArea extends PositionComponent {
  final Vector2 viewportSize;
  final double totalContentHeight;

  late final ClipComponent clipComponent;
  late final PositionComponent scrollContent;

  double _scrollOffset = 0;
  double _maxScrollOffset = 0;

  ScrollableContentArea({
    required this.viewportSize,
    required this.totalContentHeight,
    required Vector2 position,
  }) : super(position: position, size: viewportSize);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    clipComponent = ClipComponent.rectangle(size: viewportSize);
    add(clipComponent);

    scrollContent = PositionComponent();
    clipComponent.add(scrollContent);

    _maxScrollOffset = (totalContentHeight - viewportSize.y).clamp(
      0,
      double.infinity,
    );
  }

  void scrollBy(double delta) {
    _scrollOffset = (_scrollOffset + delta).clamp(0, _maxScrollOffset);
    scrollContent.position = Vector2(0, -_scrollOffset);
  }

  void scrollTo(double offset) {
    _scrollOffset = offset.clamp(0, _maxScrollOffset);
    scrollContent.position = Vector2(0, -_scrollOffset);
  }

  PositionComponent get content => scrollContent;
  double get maxScroll => _maxScrollOffset;
  double get currentScroll => _scrollOffset;
}

// ---------------- ScrollDetectorComponent ----------------
class ScrollDetectorComponent extends PositionComponent with DragCallbacks {
  final Function(double) onScroll;

  ScrollDetectorComponent({
    required this.onScroll,
    required Vector2 size,
    required Vector2 position,
    int priority = 0,
  }) : super(size: size, position: position) {
    this.priority = priority;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    double dy = 0;
    try {
      dy = event.localDelta.y;
    } catch (_) {
      try {
        final maybe = (event as dynamic).delta;
        if (maybe is Offset) dy = maybe.dy;
        if (maybe is Vector2) dy = maybe.y;
      } catch (_) {
        dy = 0;
      }
    }
    if (dy != 0) onScroll(-dy);
  }
}

// ---------------- MenhLuanScreen ----------------
class MenhLuanScreen extends BaseMenuScreen {
  late ScrollableContentArea scrollableArea;

  ManhGhepTabContent? _manhGhepContent;
  BiKipTabContent? _biKipContent;

  final List<ConstellationSkill> constellationSkills = [
    ConstellationSkill(
      id: 'skill_1',
      itemKey: 'scroll_brown',
      x: 0,
      y: -130,
      owned: true,
      level: 1,
      name: 'Tên công pháp 1',
    ),
    ConstellationSkill(
      id: 'skill_2',
      itemKey: 'book_red',
      x: -100,
      y: 127,
      owned: true,
      level: 1,
      name: 'Tên công pháp 2',
    ),
    ConstellationSkill(
      id: 'skill_3',
      itemKey: 'book_purple',
      x: 96,
      y: 120,
      owned: true,
      level: 1,
      name: 'Tên công pháp 3',
    ),
    ConstellationSkill(
      id: 'skill_4',
      itemKey: 'book_gold',
      x: 140,
      y: -50,
      owned: true,
      level: 1,
      name: 'Tên công pháp 4',
    ),
    ConstellationSkill(
      id: 'skill_5',
      itemKey: 'book_blue',
      x: -127,
      y: -43,
      owned: true,
      level: 1,
      name: 'Tên công pháp 5',
    ),
  ];

  final List<GridItem> manhGhepItems = [
    // ✅ Tiên Giai
    GridItem('book_gray', 'Tốc độ t...', 1, 40, false, tier: ItemTier.tienGiai),
    GridItem(
      'scroll_brown',
      'Tốc độ t...',
      1,
      40,
      false,
      tier: ItemTier.tienGiai,
    ),
    GridItem(
      'book_arrow',
      'Tốc độ t...',
      1,
      40,
      false,
      tier: ItemTier.tienGiai,
    ),
    GridItem('book_seal', 'Tốc độ t...', 1, 40, false, tier: ItemTier.tienGiai),

    // ✅ Địa Giai
    GridItem(
      'book_purple',
      'Tốc độ t...',
      40,
      40,
      false,
      tier: ItemTier.diaGiai,
    ),
    GridItem('book_black', 'Tốc độ t...', 1, 40, false, tier: ItemTier.diaGiai),
    GridItem(
      'book_ritual',
      'Tốc độ t...',
      1,
      40,
      false,
      tier: ItemTier.diaGiai,
    ),
    GridItem(
      'scroll_fire',
      'Tốc độ t...',
      40,
      40,
      false,
      tier: ItemTier.diaGiai,
    ),

    // ✅ Huyền Giai
    GridItem(
      'book_huyen_1',
      'Thuật H1',
      1,
      40,
      false,
      tier: ItemTier.huyenGiai,
    ),
    GridItem(
      'book_huyen_2',
      'Thuật H2',
      1,
      40,
      false,
      tier: ItemTier.huyenGiai,
    ),
    GridItem(
      'book_huyen_3',
      'Thuật H3',
      1,
      40,
      false,
      tier: ItemTier.huyenGiai,
    ),
    GridItem(
      'book_huyen_4',
      'Thuật H4',
      1,
      40,
      false,
      tier: ItemTier.huyenGiai,
    ),

    // ✅ Hoàng Giai
    GridItem(
      'book_hoang_1',
      'Thuật Ho1',
      1,
      40,
      false,
      tier: ItemTier.hoangGiai,
    ),
    GridItem(
      'book_hoang_2',
      'Thuật Ho2',
      1,
      40,
      false,
      tier: ItemTier.hoangGiai,
    ),
    GridItem(
      'book_hoang_3',
      'Thuật Ho3',
      1,
      40,
      false,
      tier: ItemTier.hoangGiai,
    ),
    GridItem(
      'book_hoang_4',
      'Thuật Ho4',
      1,
      40,
      false,
      tier: ItemTier.hoangGiai,
    ),
  ];

  final List<GridItem> biKipItems = [
    // ✅ Tiên Giai
    GridItem(
      'book_flame',
      'Hỏa thuật...',
      20,
      20,
      true,
      tier: ItemTier.tienGiai,
    ),
    GridItem(
      'book_water',
      'Thủy thuật...',
      1,
      20,
      false,
      tier: ItemTier.tienGiai,
    ),
    GridItem(
      'book_nature',
      'Mộc thuật...',
      1,
      20,
      false,
      tier: ItemTier.tienGiai,
    ),
    GridItem(
      'book_metal',
      'Kim thuật...',
      20,
      20,
      true,
      tier: ItemTier.tienGiai,
    ),

    // ✅ Địa Giai
    GridItem('book_ice', 'Băng thuật...', 1, 20, false, tier: ItemTier.diaGiai),
    GridItem(
      'scroll_light',
      'Quang thuật...',
      1,
      20,
      false,
      tier: ItemTier.diaGiai,
    ),
    GridItem(
      'card_blue',
      'Phong thuật...',
      1,
      20,
      false,
      tier: ItemTier.diaGiai,
    ),
    GridItem('card_red', 'Lôi thuật...', 1, 20, false, tier: ItemTier.diaGiai),

    // ✅ Huyền Giai
    GridItem(
      'book_huyen_1',
      'Thuật H1',
      1,
      20,
      false,
      tier: ItemTier.huyenGiai,
    ),
    GridItem(
      'book_huyen_2',
      'Thuật H2',
      1,
      20,
      false,
      tier: ItemTier.huyenGiai,
    ),
    GridItem(
      'book_huyen_3',
      'Thuật H3',
      1,
      20,
      false,
      tier: ItemTier.huyenGiai,
    ),
    GridItem(
      'book_huyen_4',
      'Thuật H4',
      1,
      20,
      false,
      tier: ItemTier.huyenGiai,
    ),

    // ✅ Hoàng Giai
    GridItem(
      'book_hoang_1',
      'Thuật Ho1',
      1,
      20,
      false,
      tier: ItemTier.hoangGiai,
    ),
    GridItem(
      'book_hoang_2',
      'Thuật Ho2',
      1,
      20,
      false,
      tier: ItemTier.hoangGiai,
    ),
    GridItem(
      'book_hoang_3',
      'Thuật Ho3',
      1,
      20,
      false,
      tier: ItemTier.hoangGiai,
    ),
    GridItem(
      'book_hoang_4',
      'Thuật Ho4',
      1,
      20,
      false,
      tier: ItemTier.hoangGiai,
    ),
  ];

  TabHeaderComponent? manhGhepTab;
  TabHeaderComponent? biKipTab;

  MenhLuanScreen({VoidCallback? onBack})
    : super(
        screenTitle: 'Mệnh luân',
        primaryColor: Colors.orangeAccent,
        onBackToHome: onBack,
      );

  TabType currentTab = TabType.manhGhep;

  @override
  Future<void> buildContent(PositionComponent host, Vector2 hostSize) async {
    print('🏗️ Building MenhLuanScreen content (ONCE)');

    final scrollStartY = -60.0;
    final remainingHeight = hostSize.y - scrollStartY - 20;

    // ✅ Layout constants
    final titleHeight = 80.0;
    final titleSpacing = 20.0;
    final constellationHeight = 400.0;
    final constellationSpacing = 20.0;
    final tabHeaderHeight = 50.0;
    final tabHeaderSpacing = 10.0;

    final maxTabContentHeight = math.max(
      _calculateTabHeight(manhGhepItems),
      _calculateTabHeight(biKipItems),
    );

    final totalContentHeight =
        titleHeight +
        titleSpacing +
        constellationHeight +
        constellationSpacing +
        tabHeaderHeight +
        tabHeaderSpacing +
        maxTabContentHeight +
        100; // bottom padding

    scrollableArea = ScrollableContentArea(
      viewportSize: Vector2(hostSize.x, remainingHeight),
      totalContentHeight: totalContentHeight + 200,
      position: Vector2(0, scrollStartY),
    );
    await host.add(scrollableArea);

    final scrollDetector = ScrollDetectorComponent(
      onScroll: handleScroll,
      size: Vector2(hostSize.x, remainingHeight),
      position: Vector2(0, scrollStartY),
    );
    await host.add(scrollDetector);

    // ✅ Build content với layout tracking
    var currentY = 0.0;

    // 1. Title - ADD VÀO SCROLL CONTENT
    scrollableArea.content.add(
      TitleWithBackground(title: 'Mệnh luân', hostSize: hostSize)
        ..anchor = Anchor.center
        ..position = Vector2(hostSize.x / 2 - 190, currentY + 40),
    );
    currentY += titleHeight + titleSpacing;

    // 2. Constellation
    await _addConstellationToContainer(
      scrollableArea.content,
      hostSize,
      currentY,
    );
    currentY += constellationHeight + constellationSpacing;

    // 3. Tab headers
    await _buildTabHeaders(scrollableArea.content, currentY, hostSize.x - 120);
    currentY += tabHeaderHeight + tabHeaderSpacing;

    // 4. Tab contents
    await _initializeAndAddTabContents(currentY);

    // 5. Set initial visibility
    _updateTabVisibility(currentTab);

    //thanh scrolll bên cạnh để debug scroll
    // if (totalContentHeight > remainingHeight) {
    //   _addScrollIndicator(host, hostSize, scrollStartY, remainingHeight);
    // }
  }

  Future<void> _initializeAndAddTabContents(double startY) async {
    print('📦 Initializing and adding BOTH tab contents to tree (ONCE)');

    final contentSize = Vector2(size.x, 0);

    _manhGhepContent = ManhGhepTabContent(
      items: manhGhepItems,
      contentSize: contentSize,
      onItemTapped: _onItemTapped,
    );
    _manhGhepContent!.position = Vector2(0, startY);

    _biKipContent = BiKipTabContent(
      items: biKipItems,
      contentSize: contentSize,
      onItemTapped: _onItemTapped,
    );
    _biKipContent!.position = Vector2(0, startY);

    await scrollableArea.content.add(_manhGhepContent!);
    await scrollableArea.content.add(_biKipContent!);

    print('   ↳ Both tabs added to component tree');
  }

  void _updateTabVisibility(TabType tabType) {
    print('👁️ Toggling visibility: $tabType');

    if (tabType == TabType.manhGhep) {
      _manhGhepContent?.setVisible(true);
      _biKipContent?.setVisible(false);
    } else {
      _manhGhepContent?.setVisible(false);
      _biKipContent?.setVisible(true);
    }
  }

  double _calculateTabHeight(List<GridItem> items) {
    final itemSize = 80.0;
    final spacing = 20.0;
    final labelHeight = 40.0;
    final itemsPerRow = 4;
    final rows = (items.length / itemsPerRow).ceil();

    return 50 + rows * (itemSize + labelHeight + spacing);
  }

  Future<void> _buildTabHeaders(
    PositionComponent container,
    double y,
    double width,
  ) async {
    print('🏷️ Building tab headers (ONCE)');

    final tabWidth = 140.0;
    final tabHeight = 40.0;
    final spacing = 20.0;
    final startX = (width - (tabWidth * 2 + spacing)) / 2;

    manhGhepTab = TabHeaderComponent(
      title: 'Mảnh ghép',
      tabType: TabType.manhGhep,
      isActive: currentTab == TabType.manhGhep,
      onTap: _onTabClicked,
      width: tabWidth,
      height: tabHeight,
      activeColor: primaryColor,
      position: Vector2(startX, y),
      tapAreaWidth: 145.0,
      tapAreaHeight: 50.0,
      tapAreaOffsetX: 60.0,
      tapAreaOffsetY: 10.0,
    );
    await container.add(manhGhepTab!);

    biKipTab = TabHeaderComponent(
      title: 'Bí kíp',
      tabType: TabType.biKip,
      isActive: currentTab == TabType.biKip,
      onTap: _onTabClicked,
      width: tabWidth,
      height: tabHeight,
      activeColor: primaryColor,
      position: Vector2(startX + tabWidth + spacing, y),
      tapAreaWidth: 145.0,
      tapAreaHeight: 50.0,
      tapAreaOffsetX: 70.0,
      tapAreaOffsetY: 10.0,
    );
    await container.add(biKipTab!);

    print('   ↳ Tabs created with custom tap areas');
  }

  void _onTabClicked(TabType newTab) async {
    print('🔄 _onTabClicked called with: $newTab');
    print('   Current tab: $currentTab');

    if (currentTab == newTab) {
      print('   ↳ Same tab, ignoring');
      return;
    }

    print('   ↳ Switching from $currentTab to $newTab');

    currentTab = newTab;

    manhGhepTab?.setActive(currentTab == TabType.manhGhep);
    biKipTab?.setActive(currentTab == TabType.biKip);

    _updateTabVisibility(newTab);

    scrollableArea.scrollTo(0);
  }

  void _onItemTapped(GridItem item) {
    print('Tapped on: ${item.name}');
  }

  Future<void> _addConstellationToContainer(
    PositionComponent container,
    Vector2 hostSize,
    double yPosition,
  ) async {
    print('⭐ Building constellation (ONCE)');

    final constellationContainer = PositionComponent()
      ..anchor = Anchor.center
      ..position = Vector2(hostSize.x / 2, yPosition + 200);

    final background =
        ConstellationBackground(backgroundAsset: 'items/Vongphep.png')
          ..size = Vector2(350, 350)
          ..anchor = Anchor.center
          ..opacity = 0.5;
    constellationContainer.add(background);

    final centerText = CenterDescriptionText()
      ..anchor = Anchor.center
      ..position = Vector2.zero();
    constellationContainer.add(centerText);

    for (final skill in constellationSkills) {
      final skillComponent = ConstellationSkillComponent(skill)
        ..anchor = Anchor.center
        ..position = skill.getPosition()
        ..onAssignSkill = (slot) {
          // Khi tap vào skill, mở picker
          _showSkillsPicker(slot);
        };

      constellationContainer.add(skillComponent);
    }

    container.add(constellationContainer);
  }

  // Hàm mở picker
  void _showSkillsPicker(ConstellationSkillComponent targetSlot) {
    final availableSkills = constellationSkills.where((s) {
      return s.owned && s != targetSlot.skill;
    }).toList();

    if (availableSkills.isEmpty) return;

    final pickerSize = Vector2(200, 250);
    final pickerPosition =
        targetSlot.position - Vector2(pickerSize.x / 2, pickerSize.y + 20);

    final picker = SkillsPicker(
      targetSlot: targetSlot,
      availableSkills: availableSkills,
      position: pickerPosition,
      size: pickerSize,
      onClose: () {
        // gọi thêm logic khác nếu cần
        print('Picker closed');
      },
    );

    // sau đó thêm vào cây component
    scrollableArea.content.add(picker);

    // Add picker vào scrollContent hoặc host container
    // scrollableArea.content.add(picker);
  }

  void _addScrollIndicator(
    PositionComponent host,
    Vector2 hostSize,
    double scrollStartY,
    double remainingHeight,
  ) {
    final scrollBarWidth = 6.0;
    final scrollBarX = hostSize.x - 15;

    host.add(
      RectangleComponent(
        position: Vector2(scrollBarX, scrollStartY),
        size: Vector2(scrollBarWidth, remainingHeight),
        paint: Paint()..color = Colors.grey.withOpacity(0.3),
      )..anchor = Anchor.topLeft,
    );

    final totalHeight = scrollableArea.totalContentHeight;
    final thumbHeight = (remainingHeight * remainingHeight / totalHeight).clamp(
      20.0,
      remainingHeight,
    );
    host.add(
      RectangleComponent(
        position: Vector2(scrollBarX, scrollStartY),
        size: Vector2(scrollBarWidth, thumbHeight),
        paint: Paint()..color = Colors.grey.withOpacity(0.7),
      )..anchor = Anchor.topLeft,
    );
  }

  void handleScroll(double delta) {
    scrollableArea.scrollBy(delta);
  }

  void scrollToPosition(double position) {
    scrollableArea.scrollTo(position);
  }
}
