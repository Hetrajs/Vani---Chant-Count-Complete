/// Mantra data model
class Mantra {
  const Mantra({
    required this.id,
    required this.name,
    required this.text,
    required this.targetCount,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String text;
  final int targetCount;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  Mantra copyWith({
    String? id,
    String? name,
    String? text,
    int? targetCount,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Mantra(
      id: id ?? this.id,
      name: name ?? this.name,
      text: text ?? this.text,
      targetCount: targetCount ?? this.targetCount,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'text': text,
      'target_count': targetCount,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Mantra.fromMap(Map<String, dynamic> map) {
    return Mantra(
      id: map['id'] as String,
      name: map['name'] as String,
      text: map['text'] as String,
      targetCount: map['target_count'] as int,
      sortOrder: map['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Mantra && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
