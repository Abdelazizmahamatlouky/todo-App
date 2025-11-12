class Category {
  final String id;
  final String name;
  final String color;
  final String icon;

  Category({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
  });

  static List<Category> defaultCategories = [
    Category(id: '1', name: 'Travail', color: '0xFF4285F4', icon: '💼'),
    Category(id: '2', name: 'Personnel', color: '0xFF34A853', icon: '🏠'),
    Category(id: '3', name: 'Courses', color: '0xFFFBBC05', icon: '🛒'),
    Category(id: '4', name: 'Santé', color: '0xFFEA4335', icon: '🏥'),
    Category(id: '5', name: 'Loisirs', color: '0xFF9C27B0', icon: '🎮'),
  ];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'icon': icon,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      color: json['color'],
      icon: json['icon'],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}