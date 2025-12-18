/// manh_ghep_tab_content.dart
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/items/book_slot.dart';
import 'package:tu_tien_game/components/items/get_miniicon.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/base_content.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/clickable_components.dart';
import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/tabs/fate_component.dart';

class ManhGhepTabContent extends BaseTabContent with HasGameRef {
  final List<GridItem> items;
  final Function(GridItem)? onItemTapped;

  ManhGhepTabContent({
    required this.items,
    required Vector2 contentSize,
    this.onItemTapped,
  }) : super(contentSize: contentSize);

  @override
  Future<void> buildContent() async {
    final itemSize = 80.0;
    final spacing = 15.0;
    final startX = 10.0;
    var currentY = 20.0;

    // Group items by tier
    final tiers = {
      ItemTier.tienGiai: items
          .where((i) => i.tier == ItemTier.tienGiai)
          .toList(),
      ItemTier.diaGiai: items.where((i) => i.tier == ItemTier.diaGiai).toList(),
      ItemTier.huyenGiai: items
          .where((i) => i.tier == ItemTier.huyenGiai)
          .toList(),
      ItemTier.hoangGiai: items
          .where((i) => i.tier == ItemTier.hoangGiai)
          .toList(),
    };

    final tierNames = {
      ItemTier.tienGiai: 'Tiên Giai',
      ItemTier.diaGiai: 'Địa Giai',
      ItemTier.huyenGiai: 'Huyền Giai',
      ItemTier.hoangGiai: 'Hoàng Giai',
    };

    final tierColors = {
      ItemTier.tienGiai: const Color(0xFFFFC107),
      ItemTier.diaGiai: const Color(0xFFFF9800),
      ItemTier.huyenGiai: const Color(0xFFFF6B35),
      ItemTier.hoangGiai: const Color(0xFFFFD54F),
    };

    for (final tier in tiers.keys) {
      final sectionItems = tiers[tier]!;
      if (sectionItems.isNotEmpty) {
        currentY = await _buildSingleRowSection(
          tierNames[tier]!,
          sectionItems,
          currentY,
          startX,
          itemSize,
          spacing,
          tierColors[tier]!,
        );
      }
    }
  }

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

    await _addSectionDivider(title, currentY, titleColor);
    currentY += 40;

    final availableWidth = contentSize.x - startX * 2;
    final totalSpacing = spacing * (sectionItems.length - 1);
    final calculatedItemSize =
        (availableWidth - totalSpacing) / sectionItems.length;
    final finalItemSize = calculatedItemSize.clamp(60.0, itemSize);

    for (int i = 0; i < sectionItems.length; i++) {
      final item = sectionItems[i];
      final itemX = startX + i * (finalItemSize + spacing);
      final itemY = currentY;

      final isMax = item.level >= item.maxLevel;

      final slot = BookSlot(
        itemKey: item.itemKey,
        owned: isMax || item.owned,
        slotSize: finalItemSize,
        size: item.level,
        level: item.level,
      );
      slot.position = Vector2(itemX + 40, itemY + 30);
      slot.anchor = Anchor.topLeft;
      await add(slot);

      // Item name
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

      // Puzzle icon + level
      if (!isMax) {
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

      // Clickable area
      if (onItemTapped != null) {
        final clickArea = ClickableRectArea(
          size: Vector2(finalItemSize, finalItemSize),
          position: Vector2(itemX, itemY),
          onTap: () => onItemTapped?.call(item),
        )..anchor = Anchor.topLeft;
        await add(clickArea);
      }
    }

    currentY += finalItemSize + 40 + 30;
    return currentY;
  }

  Future<void> _addSectionDivider(String title, double y, Color color) async {
    final screenWidth = contentSize.x;
    final centerX = screenWidth / 2;

    add(
      RectangleComponent(
        position: Vector2(20, y + 12),
        size: Vector2(centerX - 80, 2),
        paint: Paint()..color = color.withOpacity(0.5),
      )..anchor = Anchor.centerLeft,
    );

    add(
      CircleComponent(
        radius: 4,
        position: Vector2(20, y + 12),
        paint: Paint()..color = color,
      )..anchor = Anchor.center,
    );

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

    add(
      RectangleComponent(
        position: Vector2(screenWidth - 20, y + 12),
        size: Vector2(centerX - 80, 2),
        paint: Paint()..color = color.withOpacity(0.5),
      )..anchor = Anchor.centerRight,
    );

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
    final sectionSpacing = 30.0;
    double totalHeight = 20.0;

    final tiers = [
      items.where((i) => i.tier == ItemTier.tienGiai).length,
      items.where((i) => i.tier == ItemTier.diaGiai).length,
      items.where((i) => i.tier == ItemTier.huyenGiai).length,
      items.where((i) => i.tier == ItemTier.hoangGiai).length,
    ];

    for (final tierCount in tiers) {
      if (tierCount > 0) {
        totalHeight += 40; // Section header
        totalHeight += itemSize; // 1 row
        totalHeight += labelHeight; // labels
        totalHeight += sectionSpacing;
      }
    }

    return totalHeight + 50;
  }
}
