import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// Models
class InventoryItem extends Equatable {
  final String id;
  final String name;
  final int quantity;
  final String quality;
  final String category;
  final Map<String, dynamic> properties;
  
  const InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.quality,
    required this.category,
    this.properties = const {},
  });
  
  InventoryItem copyWith({
    String? id,
    String? name,
    int? quantity,
    String? quality,
    String? category,
    Map<String, dynamic>? properties,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      quality: quality ?? this.quality,
      category: category ?? this.category,
      properties: properties ?? this.properties,
    );
  }
  
  @override
  List<Object?> get props => [id, name, quantity, quality, category, properties];
}

// Events
abstract class InventoryEvent extends Equatable {
  const InventoryEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadInventory extends InventoryEvent {}

class AddItem extends InventoryEvent {
  final InventoryItem item;
  
  const AddItem(this.item);
  
  @override
  List<Object> get props => [item];
}

class RemoveItem extends InventoryEvent {
  final String itemId;
  final int quantity;
  
  const RemoveItem({
    required this.itemId,
    this.quantity = 1,
  });
  
  @override
  List<Object> get props => [itemId, quantity];
}

class UseItem extends InventoryEvent {
  final String itemId;
  
  const UseItem(this.itemId);
  
  @override
  List<Object> get props => [itemId];
}

// States
abstract class InventoryState extends Equatable {
  const InventoryState();
  
  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {}

class InventoryLoading extends InventoryState {}

class InventoryLoaded extends InventoryState {
  final List<InventoryItem> items;
  
  const InventoryLoaded(this.items);
  
  @override
  List<Object> get props => [items];
}

class InventoryError extends InventoryState {
  final String message;
  
  const InventoryError(this.message);
  
  @override
  List<Object> get props => [message];
}

// BLoC
class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  InventoryBloc() : super(InventoryInitial()) {
    on<LoadInventory>(_onLoadInventory);
    on<AddItem>(_onAddItem);
    on<RemoveItem>(_onRemoveItem);
    on<UseItem>(_onUseItem);
  }

  Future<void> _onLoadInventory(LoadInventory event, Emitter<InventoryState> emit) async {
    emit(InventoryLoading());
    
    try {
      // TODO: Load from service/repository
      // Mock data for now
      final items = <InventoryItem>[
        const InventoryItem(
          id: 'cultivation_pill_1',
          name: 'Tây Tuỳ Đan',
          quantity: 5,
          quality: 'cao',
          category: 'cultivation',
          properties: {'exp': 80, 'timeout': 3600},
        ),
        const InventoryItem(
          id: 'cultivation_pill_2',
          name: 'Huyết Linh Đan',
          quantity: 2,
          quality: 'tuyệt phẩm',
          category: 'cultivation',
          properties: {'exp': 150, 'timeout': 7200},
        ),
      ];
      
      emit(InventoryLoaded(items));
    } catch (e) {
      emit(InventoryError('Failed to load inventory: $e'));
    }
  }

  void _onAddItem(AddItem event, Emitter<InventoryState> emit) {
    if (state is InventoryLoaded) {
      final currentItems = List<InventoryItem>.from((state as InventoryLoaded).items);
      final existingIndex = currentItems.indexWhere((item) => item.id == event.item.id);
      
      if (existingIndex != -1) {
        // Update quantity of existing item
        currentItems[existingIndex] = currentItems[existingIndex].copyWith(
          quantity: currentItems[existingIndex].quantity + event.item.quantity,
        );
      } else {
        // Add new item
        currentItems.add(event.item);
      }
      
      emit(InventoryLoaded(currentItems));
    }
  }

  void _onRemoveItem(RemoveItem event, Emitter<InventoryState> emit) {
    if (state is InventoryLoaded) {
      final currentItems = List<InventoryItem>.from((state as InventoryLoaded).items);
      final itemIndex = currentItems.indexWhere((item) => item.id == event.itemId);
      
      if (itemIndex != -1) {
        final item = currentItems[itemIndex];
        if (item.quantity > event.quantity) {
          // Reduce quantity
          currentItems[itemIndex] = item.copyWith(
            quantity: item.quantity - event.quantity,
          );
        } else {
          // Remove item completely
          currentItems.removeAt(itemIndex);
        }
        
        emit(InventoryLoaded(currentItems));
      }
    }
  }

  void _onUseItem(UseItem event, Emitter<InventoryState> emit) {
    if (state is InventoryLoaded) {
      final currentItems = List<InventoryItem>.from((state as InventoryLoaded).items);
      final itemIndex = currentItems.indexWhere((item) => item.id == event.itemId);
      
      if (itemIndex != -1) {
        final item = currentItems[itemIndex];
        if (item.quantity > 1) {
          // Reduce quantity
          currentItems[itemIndex] = item.copyWith(
            quantity: item.quantity - 1,
          );
        } else {
          // Remove item
          currentItems.removeAt(itemIndex);
        }
        
        emit(InventoryLoaded(currentItems));
      }
    }
  }
}

