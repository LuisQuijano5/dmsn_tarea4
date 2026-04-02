class CategoryDAO {
  int? id;
  String? name;
  String? description;

  CategoryDAO({this.id, this.name, this.description});

  factory CategoryDAO.fromMap(Map<String, dynamic> map) {
    return CategoryDAO(
      id: map['id'],
      name: map['name'],
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'description': description};
  }
}