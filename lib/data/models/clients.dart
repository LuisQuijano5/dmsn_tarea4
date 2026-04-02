class ClientDAO{
  int? id;
  String? name;
  String? lastName;
  String? birth;
  String? email;   
  String? phone;   
  String? address;   

  // NOmbrado
  ClientDAO({this.id, this.name, this.lastName, this.birth, this.email, this.phone, this.address});

  factory ClientDAO.fromMap(Map<String, dynamic> client){
    return ClientDAO(
      id: client['id'],
      name: client['name'],
      lastName: client['last_name'],
      birth: client['birth'],
      email: client['email'],
      phone: client['phone'],
      address: client['address'],
    );
  }

  Map<String, dynamic> toMap(){
    return {
      'id': id,
      'name': name,
      'last_name': lastName,
      'birth': birth,
      'email': email,
      'phone': phone,
      'address': address
    };
  }
}