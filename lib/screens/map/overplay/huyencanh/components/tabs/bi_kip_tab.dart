/// bi_kip_tab_content.dart
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/book_slot.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/base_content.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/clickable_components.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/fate_component.dart';

class BiKipTabContent extends BaseTabContent with HasGameRef {
  final List<GridItem> items;
  final Function(GridItem)? onItemTapped;

  BiKipTabContent({
    required this.items,
    required Vector2 contentSize,
    this.onItemTapped,
  }) : super(contentSize: contentSize);

  @override
  Future<void> buildContent() async {
    print('📦 BiKipTabContent.buildContent() called');

    final itemSize = 80.0;
    final spacing = 15.0;
    final startX = 10.0;
    var currentY = 20.0;

    // ✅ Group items by tier
    final tienGiaiItems = items
        .where((i) => i.tier == ItemTier.tienGiai)
        .toList();
    final diaGiaiItems = items
        .where((i) => i.tier == ItemTier.diaGiai)
        .toList();
    final huyenGiaiItems = items
        .where((i) => i.tier == ItemTier.huyenGiai)
        .toList();
    final hoangGiaiItems = items
        .where((i) => i.tier == ItemTier.hoangGiai)
        .toList();

    // ✅ Build sections - MỖI TIER 1 DÒNG
    if (tienGiaiItems.isNotEmpty) {
      currentY = await _buildSingleRowSection(
        'Tiên Giai',
        tienGiaiItems,
        currentY,
        startX,
        itemSize,
        spacing,
        const Color(0xFFFFC107),
      );
    }

    if (diaGiaiItems.isNotEmpty) {
      currentY = await _buildSingleRowSection(
        'Địa Giai',
        diaGiaiItems,
        currentY,
        startX,
        itemSize,
        spacing,
        const Color(0xFFFF9800),
      );
    }

    if (huyenGiaiItems.isNotEmpty) {
      currentY = await _buildSingleRowSection(
        'Huyền Giai',
        huyenGiaiItems,
        currentY,
        startX,
        itemSize,
        spacing,
        const Color(0xFFFF6B35),
      );
    }

    if (hoangGiaiItems.isNotEmpty) {
      currentY = await _buildSingleRowSection(
        'Hoàng Giai',
        hoangGiaiItems,
        currentY,
        startX,
        itemSize,
        spacing,
        const Color(0xFFFFD54F),
      );
    }
    // ✅ Preload puzzle sprite (1 lần duy nhất)
    Sprite? puzzleSprite;
    try {
      final miniIconGame = GetMiniIconGame();
      final coords = GetMiniIcon.getCoords('puzzle');
      if (coords != null) {
        final image = await gameRef.images.load(miniIconGame.spriteAsset);
        puzzleSprite = await spriteAtImageRect(
          image,
          gridX: coords.item1,
          gridY: coords.item2,
          tileWidth: miniIconGame.tileWidth,
          tileHeight: miniIconGame.tileHeight,
        );
        debugPrint('✅ Puzzle sprite loaded successfully');
      }
    } catch (e) {
      debugPrint('⚠️ Error preloading puzzle sprite: $e');
    }
  }

  /// ✅ Build section với TẤT CẢ items trên 1 DÒNG NGANG
  Future<double> _buildSingleRowSection(
    String title,
    List<GridItem> sectionItems,
    double startY,
    double startX,
    double itemSize,
    double spacing,
    Color titleColor,
  ) async {
    var currentY = startY;

    // Section divider với title
    await _addSectionDivider(title, currentY, titleColor);
    currentY += 40;

    // Calculate item size để fit tất cả items vào 1 dòng
    final availableWidth = contentSize.x - startX * 2;
    final totalSpacing = spacing * (sectionItems.length - 1);
    final calculatedItemSize =
        (availableWidth - totalSpacing) / sectionItems.length;

    // Use smaller of default size or calculated size
    final finalItemSize = calculatedItemSize.clamp(60.0, itemSize);

    // Build items trên 1 dòng ngang
    for (int i = 0; i < sectionItems.length; i++) {
      final item = sectionItems[i];
      final itemX = startX + i * (finalItemSize + spacing);
      final itemY = currentY;

      final isMax = item.level >= item.maxLevel;

      // --- BookSlot ---
      final slot = BookSlot(
        itemKey: item.itemKey,
        owned: isMax || item.owned, // max level thì xem như owned
        slotSize: finalItemSize,
        size: item.level,
        level: item.level,
      );
      slot.position = Vector2(itemX + 40, itemY + 30);
      slot.anchor = Anchor.topLeft;
      await add(slot);

      // --- Item name ---
      add(
        TextComponent(
          text: item.name,
          anchor: Anchor.topCenter,
          position: Vector2(
            itemX + finalItemSize / 2,
            itemY + finalItemSize + 2,
          ),
          textRenderer: TextPaint(
            style: TextStyle(
              color: isMax || item.owned ? Colors.black : Colors.black38,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

      // --- Puzzle icon + level text ---
      if (!isMax) {
        // chỉ hiện puzzle icon khi chưa max level
        try {
          final miniIconGame = GetMiniIconGame();
          final coords = GetMiniIcon.getCoords('puzzle');
          if (coords != null) {
            final image = await gameRef.images.load(miniIconGame.spriteAsset);
            final iconSprite = await spriteAtImageRect(
              image,
              gridX: coords.item1,
              gridY: coords.item2,
              tileWidth: miniIconGame.tileWidth,
              tileHeight: miniIconGame.tileHeight,
            );

            add(
              SpriteComponent(
                sprite: iconSprite,
                size: Vector2(36, 36),
                position: Vector2(
                  itemX + finalItemSize / 2 - 10,
                  itemY + finalItemSize + 12,
                ),
                anchor: Anchor.topRight,
              ),
            );

            add(
              TextComponent(
                text: '${item.level}/${item.maxLevel}',
                anchor: Anchor.topLeft,
                position: Vector2(
                  itemX + finalItemSize / 2 - 14,
                  itemY + finalItemSize + 20,
                ),
                textRenderer: TextPaint(
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }
        } catch (e) {
          debugPrint('⚠️ Error loading puzzle icon: $e');
        }
      }

      // --- Click area ---
      if (onItemTapped != null) {
        final clickArea = ClickableRectArea(
          size: Vector2(finalItemSize, finalItemSize),
          position: Vector2(itemX, itemY),
          onTap: () => onItemTapped?.call(item),
        )..anchor = Anchor.topLeft;
        await add(clickArea);
      }
    }

    // Next section Y
    currentY += finalItemSize + 40 + 30; // item + labels + spacing
    return currentY;
  }

  Future<void> _addSectionDivider(String title, double y, Color color) async {
    final screenWidth = contentSize.x;
    final centerX = screenWidth / 2;

    // Left line với dot
    add(
      RectangleComponent(
        position: Vector2(20, y + 12),
        size: Vector2(centerX - 80, 2),
        paint: Paint()..color = color.withOpacity(0.5),
      )..anchor = Anchor.centerLeft,
    );

    // Left dot
    add(
      CircleComponent(
        radius: 4,
        position: Vector2(20, y + 12),
        paint: Paint()..color = color,
      )..anchor = Anchor.center,
    );

    // Title text
    add(
      TextComponent(
        text: title,
        anchor: Anchor.center,
        position: Vector2(centerX, y + 12),
        textRenderer: TextPaint(
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.5),
                offset: const Offset(1, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );

    // Right line với dot
    add(
      RectangleComponent(
        position: Vector2(screenWidth - 20, y + 12),
        size: Vector2(centerX - 80, 2),
        paint: Paint()..color = color.withOpacity(0.5),
      )..anchor = Anchor.centerRight,
    );

    // Right dot
    add(
      CircleComponent(
        radius: 4,
        position: Vector2(screenWidth - 20, y + 12),
        paint: Paint()..color = color,
      )..anchor = Anchor.center,
    );
  }

  @override
  double calculateContentHeight() {
    final itemSize = 80.0;
    final labelHeight = 40.0;
    final sectionHeaderHeight = 40.0;
    final sectionSpacing = 30.0;

    double totalHeight = 20.0; // Top padding

    // Calculate height for each tier - MỖI TIER CHỈ 1 DÒNG
    final tiers = [
      items.where((i) => i.tier == ItemTier.tienGiai).length,
      items.where((i) => i.tier == ItemTier.diaGiai).length,
      items.where((i) => i.tier == ItemTier.huyenGiai).length,
      items.where((i) => i.tier == ItemTier.hoangGiai).length,
    ];

    for (final tierCount in tiers) {
      if (tierCount > 0) {
        totalHeight += sectionHeaderHeight; // Section header
        totalHeight += itemSize; // 1 dòng items
        totalHeight += labelHeight; // Labels dưới items
        totalHeight += sectionSpacing; // Spacing giữa sections
      }
    }

    return totalHeight + 50; // Bottom padding
  }
}
