import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/circular_item_slot.dart';
import 'package:tu_tien_game/components/items/cultivation_component.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/base_menu_screen.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/title_with_background.dart';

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
    // Create clipping component
    clipComponent = ClipComponent.rectangle(size: viewportSize);
    add(clipComponent);

    // Create scrollable content container
    scrollContent = PositionComponent();
    clipComponent.add(scrollContent);

    // Calculate max scroll offset
    _maxScrollOffset = (totalContentHeight - viewportSize.y).clamp(
      0,
      double.infinity,
    );

    // Debug print
    print(
      'Scroll setup: viewportHeight=${viewportSize.y}, totalHeight=$totalContentHeight, maxScroll=$_maxScrollOffset',
    );
  }

  void scrollBy(double delta) {
    final oldOffset = _scrollOffset;
    _scrollOffset = (_scrollOffset + delta).clamp(0, _maxScrollOffset);
    scrollContent.position = Vector2(0, -_scrollOffset);

    // Debug print only if actually scrolled
    if (_scrollOffset != oldOffset) {
      print('Scrolled: offset=$_scrollOffset, max=$_maxScrollOffset');
    }
  }

  void scrollTo(double offset) {
    _scrollOffset = offset.clamp(0, _maxScrollOffset);
    scrollContent.position = Vector2(0, -_scrollOffset);
  }

  PositionComponent get content => scrollContent;
  double get maxScroll => _maxScrollOffset;
  double get currentScroll => _scrollOffset;
}

// Component for scroll handling
class ScrollDetectorComponent extends PositionComponent with DragCallbacks {
  final Function(double) onScroll;

  ScrollDetectorComponent({
    required this.onScroll,
    required Vector2 size,
    required Vector2 position,
  }) : super(size: size, position: position);

  @override
  bool onDragUpdate(DragUpdateEvent event) {
    onScroll(-event.localDelta.y);
    return true;
  }
}

// Component for dropdown button click detection
class DropdownClickArea extends PositionComponent with TapCallbacks {
  final int index;
  final VoidCallback onTap;

  DropdownClickArea({
    required this.index,
    required this.onTap,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  @override
  bool onTapDown(TapDownEvent event) {
    onTap();
    return true;
  }
}

// Component for menu item click detection
class MenuItemClickArea extends PositionComponent with TapCallbacks {
  final String elementKey;
  final int dropdownIndex;
  final Function(String) onTap;

  MenuItemClickArea({
    required this.elementKey,
    required this.dropdownIndex,
    required this.onTap,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  @override
  bool onTapDown(TapDownEvent event) {
    onTap(elementKey);
    return true;
  }
}

class NguHanhScreen extends BaseMenuScreen {
  late ScrollableContentArea scrollableArea;

  // ===== NGŨ HÀNH SYSTEM =====
  final List<String> selectedElements = [
    '',
    '',
    '',
    '',
    '',
  ]; // 5 slots selected
  int? activeDropdownIndex; // Which dropdown is currently open

  // Store references to icon components for real-time updates
  final List<PositionComponent?> dropdownIconComponents = [
    null,
    null,
    null,
    null,
    null,
  ];

  // Ngũ hành elements data với cultivation item keys
  final Map<String, Map<String, dynamic>> nguHanhElements = {
    'kim': {
      'name': 'Kim',
      'icon': '⚔️',
      'color': const Color(0xFFC0C0C0),
      'itemKey': 'sword_green', // Cultivation item key
    },
    'moc': {
      'name': 'Mộc',
      'icon': '🌳',
      'color': const Color(0xFF228B22),
      'itemKey': 'lotus_green',
    },
    'thuy': {
      'name': 'Thủy',
      'icon': '💧',
      'color': const Color(0xFF4169E1),
      'itemKey': 'orb_blue',
    },
    'hoa': {
      'name': 'Hỏa',
      'icon': '🔥',
      'color': const Color(0xFFFF4500),
      'itemKey': 'orb_fire',
    },
    'tho': {
      'name': 'Thổ',
      'icon': '🪨',
      'color': const Color(0xFF8B4513),
      'itemKey': 'robe_brown',
    },
  };

  NguHanhScreen({VoidCallback? onBack})
    : super(
        screenTitle: 'Ngũ Hành',
        primaryColor: Colors.orangeAccent,
        onBackToHome: onBack,
      );

  @override
  Future<void> buildContent(PositionComponent host, Vector2 hostSize) async {
    // ===== PHẦN CỐ ĐỊNH (KHÔNG SCROLL) =====

    // Title
    add(
      TitleWithBackground(title: 'Ngũ hành', hostSize: size)
        ..anchor = Anchor.center
        ..position = Vector2(size.x / 2 - 200, -40),
    );

    // ===== TEXT MÔ TẢ (CỐ ĐỊNH) =====
    final contentY = 20.0;
    final descY = contentY + 20;

    host.add(
      TextComponent(
        text: 'Lựa chọn pháp thuật',
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08, descY),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF2C2C2C),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );

    // Mô tả chi tiết
    final descTextY = descY + 25;
    final descText =
        'Hãy chọn 5 pháp thuật để đối phó với những người\n'
        'tu tiên khác khi họ thách đấu bạn trong lúc bạn\n'
        'đang vắng mặt, pháp thuật sẽ được sử dụng liên tục:';

    host.add(
      TextComponent(
        text: descText,
        anchor: Anchor.topLeft,
        position: Vector2(hostSize.x * 0.08, descTextY),
        textRenderer: TextPaint(
          style: const TextStyle(
            color: Color(0xFF4A4A4A),
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ),
    );

    // ===== PHẦN SCROLL (BẮT ĐẦU TỪ DROPDOWN) =====

    final scrollStartY = descTextY + 80; // Vị trí bắt đầu scroll
    final remainingHeight =
        hostSize.y - scrollStartY - 20; // Chiều cao còn lại cho scroll
    final totalContentHeight =
        _calculateScrollContentHeight(); // Tính tổng chiều cao content scroll

    // Debug print
    print(
      'Building scroll area: startY=$scrollStartY, remainingHeight=$remainingHeight, totalHeight=$totalContentHeight',
    );

    // Tạo scrollable area
    scrollableArea = ScrollableContentArea(
      viewportSize: Vector2(hostSize.x, remainingHeight),
      totalContentHeight: totalContentHeight,
      position: Vector2(0, scrollStartY),
    );
    host.add(scrollableArea);

    // Thêm scroll detector overlay
    final scrollDetector = ScrollDetectorComponent(
      onScroll: handleScroll,
      size: Vector2(hostSize.x, remainingHeight),
      position: Vector2(0, scrollStartY),
    );
    host.add(scrollDetector);

    // Build nội dung scroll
    await _buildScrollableContent(scrollableArea.content, hostSize);

    // Thêm scroll indicator nếu cần
    if (totalContentHeight > remainingHeight) {
      _addScrollIndicator(host, hostSize, scrollStartY, remainingHeight);
    }
  }

  double _calculateScrollContentHeight() {
    // Tăng giá trị để đảm bảo có scroll
    // - Dropdown: 45px
    // - Spacing: 30px
    // - Columns: 16 items * 120px mỗi item (cột dài nhất)
    // - Padding bottom: 200px (tăng lên để test)
    return 45 + 30 + (16 * 120) + 200;
  }

  Future<void> _buildScrollableContent(
    PositionComponent scrollContent,
    Vector2 hostSize,
  ) async {
    // ===== 5 DROPDOWN BUTTONS CHO NGŨ HÀNH =====
    await _buildNguHanhDropdowns(scrollContent, hostSize);
  }

  // ===== NGŨ HÀNH DROPDOWN METHODS =====

  Future<void> _buildNguHanhDropdowns(
    PositionComponent scrollContent,
    Vector2 hostSize,
  ) async {
    final dropdownY = 0.0;
    final dropdownSize = 45.0;
    final totalWidth = hostSize.x * 0.84; // Available width (92% - 8% margin)
    final dropdownSpacing =
        (totalWidth - (5 * dropdownSize)) / 4; // Equal spacing
    final dropdownStartX = hostSize.x * 0.08;

    for (int i = 0; i < 5; i++) {
      final x = dropdownStartX + i * (dropdownSize + dropdownSpacing);
      await _buildSingleDropdown(
        scrollContent,
        i,
        x,
        dropdownY,
        dropdownSize,
        hostSize,
      );
    }

    // ===== 2 COLUMNS: BỔ TRỢ & PHÁP BẢO =====
    final columnsY = dropdownY + dropdownSize + 30;
    final columnWidth = hostSize.x * 0.45;
    final leftColumnX = hostSize.x * 0.16;
    final rightColumnX = hostSize.x * 0.44;

    // Đường gạch ở giữa
    final dividerTop = columnsY - 10;
    final dividerHeight = _calculateScrollContentHeight() - dividerTop + 40;
    scrollContent.add(
      RectangleComponent(
        anchor: Anchor.topCenter,
        position: Vector2(hostSize.x / 2 - 30, dividerTop),
        size: Vector2(3, dividerHeight),
        paint: Paint()..color = const Color(0xFF1A1A1A),
      ),
    );

    // ===== CỘT TRÁI: BỔ TRỢ =====
    await _buildBoTroColumn(scrollContent, leftColumnX, columnsY, columnWidth);

    // ===== CỘT PHẢI: PHÁP BẢO =====
    await _buildPhapBaoColumn(
      scrollContent,
      rightColumnX,
      columnsY,
      columnWidth,
    );
  }

  Future<void> _buildSingleDropdown(
    PositionComponent scrollContent,
    int index,
    double x,
    double y,
    double size,
    Vector2 hostSize,
  ) async {
    // Background
    final buttonComponent = RectangleComponent(
      position: Vector2(x, y),
      size: Vector2(size, size),
      paint: Paint()..color = const Color(0xFF3D2817),
    )..anchor = Anchor.topLeft;
    scrollContent.add(buttonComponent);

    // Border
    scrollContent.add(
      RectangleComponent(
        position: Vector2(x, y),
        size: Vector2(size, size),
        paint: Paint()
          ..color = const Color(0xFFD4AF37)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )..anchor = Anchor.topLeft,
    );

    // Icon container for cultivation component or default
    final iconContainer = PositionComponent(
      position: Vector2(x + 2, y + 2), // Small margin
      size: Vector2(size - 4, size - 4),
    )..anchor = Anchor.topLeft;

    await _updateDropdownIcon(iconContainer, index);

    // Store reference to icon container for later updates
    dropdownIconComponents[index] = iconContainer;
    scrollContent.add(iconContainer);

    // Dropdown arrow
    scrollContent.add(
      TextComponent(
        text: '▼',
        anchor: Anchor.bottomRight,
        position: Vector2(x + size - 6, y + size - 6),
        textRenderer: TextPaint(
          style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 8),
        ),
      ),
    );

    // Clickable area
    final clickArea = DropdownClickArea(
      index: index,
      onTap: () => _toggleDropdown(index, x, y + size, scrollContent, hostSize),
      position: Vector2(x, y),
      size: Vector2(size, size),
    );
    scrollContent.add(clickArea);
  }

  Future<void> _updateDropdownIcon(
    PositionComponent iconContainer,
    int index,
  ) async {
    // Clear existing content
    iconContainer.removeAll(iconContainer.children);

    final selectedElement = selectedElements[index];

    if (selectedElement.isNotEmpty) {
      // Show selected cultivation item
      final itemKey = nguHanhElements[selectedElement]!['itemKey'] as String;
      final itemComponent = ItemCultivationComponent(
        itemKey: itemKey,
        position: Vector2(0, 0),
        size: iconContainer.size,
        cornerRadius: 4,
        anchor: Anchor.topLeft,
      );
      await iconContainer.add(itemComponent);
    } else {
      // Show default question mark
      iconContainer.add(
        RectangleComponent(
          size: iconContainer.size,
          paint: Paint()..color = const Color(0xFF555555),
        ),
      );
      iconContainer.add(
        TextComponent(
          text: '❓',
          anchor: Anchor.center,
          position: iconContainer.size / 2,
          textRenderer: TextPaint(style: const TextStyle(fontSize: 20)),
        ),
      );
    }
  }

  void _toggleDropdown(
    int dropdownIndex,
    double x,
    double y,
    PositionComponent scrollContent,
    Vector2 hostSize,
  ) {
    print('Dropdown $dropdownIndex clicked!');

    // Close any existing dropdown
    _closeActiveDropdown(scrollContent);

    // If clicking same dropdown, just close
    if (activeDropdownIndex == dropdownIndex) {
      activeDropdownIndex = null;
      return;
    }

    // Open new dropdown
    activeDropdownIndex = dropdownIndex;
    _showDropdownMenu(dropdownIndex, x, y, scrollContent, hostSize);
  }

  void _showDropdownMenu(
    int dropdownIndex,
    double x,
    double y,
    PositionComponent scrollContent,
    Vector2 hostSize,
  ) async {
    final menuHeight = 50.0; // Tăng height để chứa cultivation items
    final menuWidth = 140.0;

    // Ensure menu doesn't go off-screen
    final menuX = (x + menuWidth > hostSize.x)
        ? hostSize.x - menuWidth - 10
        : x;

    final menuContainer = PositionComponent(
      position: Vector2(menuX, y + 5),
      size: Vector2(menuWidth, menuHeight * 5),
    );

    // Menu background
    menuContainer.add(
      RectangleComponent(
        size: Vector2(menuWidth, menuHeight * 5),
        paint: Paint()..color = const Color(0xFF2A1810),
      ),
    );

    // Menu border
    menuContainer.add(
      RectangleComponent(
        size: Vector2(menuWidth, menuHeight * 5),
        paint: Paint()
          ..color = const Color(0xFFD4AF37)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      ),
    );

    // Menu items với ItemCultivationComponent
    final elementKeys = nguHanhElements.keys.toList();
    for (int i = 0; i < elementKeys.length; i++) {
      final elementKey = elementKeys[i];
      final element = nguHanhElements[elementKey]!;
      final itemY = i * menuHeight;

      // Item background (highlight if selected)
      final isSelected = selectedElements[dropdownIndex] == elementKey;
      menuContainer.add(
        RectangleComponent(
          position: Vector2(0, itemY),
          size: Vector2(menuWidth, menuHeight),
          paint: Paint()
            ..color = isSelected ? const Color(0xFF4A3020) : Colors.transparent,
        ),
      );

      // Cultivation item icon (40x40)
      final itemKey = element['itemKey'] as String;
      final cultivationItem = ItemCultivationComponent(
        itemKey: itemKey,
        position: Vector2(5, itemY + 5),
        size: Vector2(40, 40),
        cornerRadius: 4,
        anchor: Anchor.topLeft,
      );
      await menuContainer.add(cultivationItem);

      // Item text
      menuContainer.add(
        TextComponent(
          text: element['name'] as String,
          anchor: Anchor.centerLeft,
          position: Vector2(55, itemY + menuHeight / 2),
          textRenderer: TextPaint(
            style: TextStyle(
              color: element['color'] as Color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );

      // Clickable area for menu item
      final itemClickArea = MenuItemClickArea(
        elementKey: elementKey,
        dropdownIndex: dropdownIndex,
        onTap: (elementKey) =>
            _selectElement(dropdownIndex, elementKey, scrollContent),
        position: Vector2(0, itemY),
        size: Vector2(menuWidth, menuHeight),
      );
      menuContainer.add(itemClickArea);
    }

    // Add menu to scroll content with unique priority
    menuContainer.priority = 1000; // Ensure menu appears on top
    scrollContent.add(menuContainer);
  }

  void _selectElement(
    int dropdownIndex,
    String elementKey,
    PositionComponent scrollContent,
  ) {
    print('Selected $elementKey for dropdown $dropdownIndex');

    // Update selection
    selectedElements[dropdownIndex] = elementKey;

    // Close dropdown
    _closeActiveDropdown(scrollContent);
    activeDropdownIndex = null;

    // Update icon immediately
    _refreshDropdownDisplay(dropdownIndex, scrollContent);

    // Log current state
    print('Current selections: $selectedElements');
  }

  void _closeActiveDropdown(PositionComponent scrollContent) {
    // Remove any existing dropdown menus (priority >= 1000)
    final componentsToRemove = <Component>[];
    for (final child in scrollContent.children) {
      if (child.priority >= 1000) {
        componentsToRemove.add(child);
      }
    }
    for (final component in componentsToRemove) {
      scrollContent.remove(component);
    }
  }

  void _refreshDropdownDisplay(
    int dropdownIndex,
    PositionComponent scrollContent,
  ) async {
    // Update the icon component for this dropdown
    final iconContainer = dropdownIconComponents[dropdownIndex];
    if (iconContainer != null) {
      await _updateDropdownIcon(iconContainer, dropdownIndex);
      print('Updated dropdown $dropdownIndex with cultivation item');
    }
  }

  void _addScrollIndicator(
    PositionComponent host,
    Vector2 hostSize,
    double scrollStartY,
    double remainingHeight,
  ) {
    // Thanh scroll bên phải
    final scrollBarWidth = 6.0;
    final scrollBarX = hostSize.x - 15;

    // Background của scroll bar
    host.add(
      RectangleComponent(
        position: Vector2(scrollBarX, scrollStartY),
        size: Vector2(scrollBarWidth, remainingHeight),
        paint: Paint()..color = Colors.grey.withOpacity(0.3),
      )..anchor = Anchor.topLeft,
    );

    // Scroll thumb (sẽ cập nhật position khi scroll)
    final thumbHeight =
        (remainingHeight * remainingHeight / _calculateScrollContentHeight())
            .clamp(20.0, remainingHeight);
    host.add(
      RectangleComponent(
        position: Vector2(scrollBarX, scrollStartY),
        size: Vector2(scrollBarWidth, thumbHeight),
        paint: Paint()..color = Colors.grey.withOpacity(0.7),
      )..anchor = Anchor.topLeft,
    );
  }

  /// Xây dựng cột "Bổ trợ" với 1 cột dọc, hiển thị theo item.key (sprite)
  Future<void> _buildBoTroColumn(
    PositionComponent host,
    double x,
    double y,
    double width,
  ) async {
    // Header
    host.add(
      TitleWithBackground(title: 'Bổ trợ', hostSize: size)
        ..anchor = Anchor.topLeft
        ..position = Vector2(x - 110, y)
        ..scale = Vector2(0.8, 0.8),
    );

    // ===== Cấu hình layout =====
    final itemSize = 70.0; // đường kính ô tròn
    final labelGap = 30.0; // khoảng cao phần text bên dưới
    final spacingY = 18.0; // khoảng cách giữa 2 ô
    final stepY = itemSize + labelGap + spacingY;
    final startY = y + 50;

    final boTroItems = [
      {'key': 'orb_blue', 'locked': false, 'name': 'Băng Cầu', 'level': 1},
      {
        'key': 'sword_flame',
        'locked': false,
        'name': 'Hỏa Nhất Duy Tâm',
        'level': 2,
      },
      {'key': 'orb_black', 'locked': false, 'name': 'Băng Phong', 'level': 3},
      {'key': 'orb_leaf', 'locked': false, 'name': 'Mộc Tâm Đồ', 'level': 4},
      {'key': 'orb_fire', 'locked': true, 'name': 'Tam Hỏa Cầu', 'level': 5},
      {
        'key': 'light_bolt',
        'locked': true,
        'name': 'Nhiệt Liệt Huỳnh Quang',
        'level': 6,
      },
      {
        'key': 'orb_lightning',
        'locked': true,
        'name': 'Nhất Tự Quang',
        'level': 7,
      },
      {'key': 'orb_wind', 'locked': true, 'name': 'Băng Hàn', 'level': 8},
      {
        'key': 'dragon_red',
        'locked': true,
        'name': 'Sát Long Hống',
        'level': 9,
      },
      {
        'key': 'crystal_blue',
        'locked': true,
        'name': 'Hắc Nguyệt Tự',
        'level': 10,
      },
      {
        'key': 'vortex_dark',
        'locked': true,
        'name': 'Hắc Tâm Cầu',
        'level': 11,
      },
      {'key': 'orb_wind', 'locked': true, 'name': 'Băng Tâm', 'level': 12},
      {
        'key': 'cross_swords',
        'locked': true,
        'name': 'Song Kích Băng Hàn',
        'level': 13,
      },
      {'key': 'thorn_green', 'locked': true, 'name': 'Mộc Roi', 'level': 14},
      {
        'key': 'sigil_moon',
        'locked': true,
        'name': 'Hạo Thiên Chùy Kích',
        'level': 15,
      },
      {
        'key': 'orb_lightning',
        'locked': true,
        'name': 'Hỏa Bộc Uy Vũ',
        'level': 16,
      },
    ];

    for (int i = 0; i < boTroItems.length; i++) {
      final item = boTroItems[i];
      final itemX = x;
      final itemY = startY + i * stepY;
      final key = item['key'] as String;
      final name = item['name'] as String;
      final locked = (item['locked'] as bool?) ?? false;
      final level = item['level'] as int?;

      // Ô tròn sprite
      await host.add(
        CircularItemSlot(
          itemKey: key,
          radius: itemSize / 2,
          locked: locked,
          position: Vector2(itemX, itemY),
          anchor: Anchor.topLeft,
        ),
      );

      final centerX = itemX + itemSize / 2;

      // Level (dòng 1)
      if (level != null) {
        host.add(
          TextComponent(
            text: 'Lv.$level',
            anchor: Anchor.topCenter,
            position: Vector2(centerX, itemY + itemSize + 6),
            textRenderer: TextPaint(
              style: const TextStyle(
                color: Color(0xFFFF6B35),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }

      // Tên công pháp (dòng 2)
      host.add(
        TextComponent(
          text: name,
          anchor: Anchor.topCenter,
          position: Vector2(centerX, itemY + itemSize + 20),
          textRenderer: TextPaint(
            style: TextStyle(
              color: locked ? Colors.black12 : const Color(0xFF4A4A4A),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }
  }

  /// Xây dựng cột "Pháp bảo" với grid items có khóa
  Future<void> _buildPhapBaoColumn(
    PositionComponent host,
    double x,
    double y,
    double width,
  ) async {
    // Header "Pháp bảo" dùng helper có sẵn
    host.add(
      TitleWithBackground(title: 'Pháp bảo', hostSize: size)
        ..anchor = Anchor.topLeft
        ..position = Vector2(x - 60, y)
        ..scale = Vector2(0.8, 0.8),
    );

    // Grid items (2 cột) - Dùng ItemCultivationComponent
    final itemSize = 80.0;
    final spacing = 12.0;
    final startY = y + 50;

    final phapBaoItems = [
      {'key': 'robe_brown', 'locked': false, 'name': 'Áo Nâu'},
      {'key': 'sword_green', 'locked': false, 'name': 'Kiếm Xanh'},
      {'key': 'boots_gold', 'locked': false, 'name': 'Giày Vàng'},
      {'key': 'orb_fire', 'locked': false, 'name': 'Cầu Lửa'},
      {'key': 'circle_gold', 'locked': true, 'name': 'Vòng Vàng'},
      {'key': 'lotus_green', 'locked': true, 'name': 'Sen Xanh'},
      {'key': 'bow_wood', 'locked': true, 'name': 'Cung Gỗ'},
      {'key': 'claw_dark', 'locked': true, 'name': 'Trảo Tối'},
      {'key': 'dragon_red', 'locked': true, 'name': 'Rồng Đỏ'},
      {'key': 'phoenix', 'locked': true, 'name': 'Phượng Hoàng'},
    ];

    for (int i = 0; i < phapBaoItems.length; i++) {
      final row = i ~/ 2;
      final col = i % 2;
      final itemX = x + col * (itemSize + spacing);
      final itemY = startY + row * (itemSize + spacing + 20);

      final item = phapBaoItems[i];
      final isLocked = item['locked'] as bool;

      // ✅ Dùng ItemCultivationComponent
      final itemComponent = ItemCultivationComponent(
        itemKey: item['key'] as String,
        position: Vector2(itemX, itemY),
        size: Vector2(itemSize, itemSize),
        cornerRadius: 8,
        anchor: Anchor.topLeft,
      );
      await host.add(itemComponent);

      // Nếu locked, thêm overlay tối + icon khóa
      if (isLocked) {
        // Overlay tối
        host.add(
          RectangleComponent(
            position: Vector2(itemX, itemY),
            size: Vector2(itemSize, itemSize),
            paint: Paint()..color = Colors.black.withOpacity(0.7),
          )..anchor = Anchor.topLeft,
        );

        // Icon khóa
        host.add(
          TextComponent(
            text: '🔒',
            anchor: Anchor.center,
            position: Vector2(itemX + itemSize / 2, itemY + itemSize / 2),
            textRenderer: TextPaint(
              style: const TextStyle(fontSize: 32, color: Colors.white70),
            ),
          ),
        );
      }

      // Tên trang bị
      host.add(
        TextComponent(
          text: item['name'] as String,
          anchor: Anchor.center,
          position: Vector2(itemX + itemSize / 2, itemY + itemSize + 12),
          textRenderer: TextPaint(
            style: TextStyle(
              color: isLocked ? Colors.white38 : const Color(0xFF4A4A4A),
              fontSize: 9,
            ),
          ),
        ),
      );
    }
  }

  // Method để handle scroll events
  void handleScroll(double delta) {
    print('handleScroll called with delta: $delta');
    scrollableArea.scrollBy(delta);
  }

  // Method để scroll tới vị trí cụ thể
  void scrollToPosition(double position) {
    scrollableArea.scrollTo(position);
  }

  // ===== API METHODS TO GET CURRENT STATE =====

  /// Lấy danh sách ngũ hành đã chọn
  List<String> getCurrentSelectedElements() {
    return List.from(selectedElements);
  }

  /// Kiểm tra xem tất cả 5 slot đã được chọn chưa
  bool isAllSlotsSelected() {
    return selectedElements.every((element) => element.isNotEmpty);
  }

  /// Reset tất cả selections
  void resetAllSelections() async {
    for (int i = 0; i < selectedElements.length; i++) {
      selectedElements[i] = '';
      // Also update the icon display
      final iconContainer = dropdownIconComponents[i];
      if (iconContainer != null) {
        await _updateDropdownIcon(iconContainer, i);
      }
    }
    print('All selections reset');
  }

  /// Set selections từ data đã lưu
  void setSelections(List<String> selections) async {
    if (selections.length == 5) {
      for (int i = 0; i < 5; i++) {
        selectedElements[i] = selections[i];
        // Also update the icon display
        final iconContainer = dropdownIconComponents[i];
        if (iconContainer != null) {
          await _updateDropdownIcon(iconContainer, i);
        }
      }
      print('Selections loaded: $selectedElements');
    }
  }
}
