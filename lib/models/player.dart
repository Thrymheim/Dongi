// مدل بازیکن
class Player {
  final String id;
  final String name;

  const Player({required this.id, required this.name});

  Player copyWith({String? id, String? name}) =>
      Player(id: id ?? this.id, name: name ?? this.name);

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'name': name};

  factory Player.fromJson(Map<String, dynamic> json) =>
      Player(id: json['id'] as String, name: json['name'] as String);

  /// شناسه‌ی یکتا برای نفر جدید
  static String newId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_counter++}';

  static int _counter = 0;

  @override
  String toString() => name;
}
