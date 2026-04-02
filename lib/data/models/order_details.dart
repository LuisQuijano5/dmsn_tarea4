class OrderDetailsDAO {
  int? idClient;
  int? noOrder;
  int? idService;
  int? quantity;

  OrderDetailsDAO({this.idClient, this.noOrder, this.idService, this.quantity});

  factory OrderDetailsDAO.fromMap(Map<String, dynamic> map) {
    return OrderDetailsDAO(
      idClient: map['id_client'],
      noOrder: map['no_order'],
      idService: map['id_service'],
      quantity: map['quantity'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_client': idClient,
      'no_order': noOrder,
      'id_service': idService,
      'quantity': quantity,
    };
  }
}