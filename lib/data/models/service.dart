class ServiceDAO {
  int? id;
  String? name;
  double? unPrice;
  String? description;
  bool? available;
  int? idCategory;

  ServiceDAO({this.id, this.name, this.unPrice, this.description, this.available, this.idCategory});

  factory ServiceDAO.fromMap(Map<String, dynamic> map) {
    return ServiceDAO(
      id: map['id'],
      name: map['name'],
      unPrice: map['un_price']?.toDouble(),
      description: map['description'],
      available: map['available'] == 1, 
      idCategory: map['id_category'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'un_price': unPrice,
      'description': description,
      'available': available == true ? 1 : 0,
      'id_category': idCategory,
    };
  }
}