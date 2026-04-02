class OrderDAO {
  int? idClient;
  int? no;
  String? status;
  String? orderDate;
  String? deliveryDate;
  bool? notify;

  OrderDAO({this.idClient, this.no, this.status, this.orderDate, this.deliveryDate, this.notify});

  factory OrderDAO.fromMap(Map<String, dynamic> map) {
    return OrderDAO(
      idClient: map['id_client'],
      no: map['no'],
      status: map['status'],
      orderDate: map['order_date'],
      deliveryDate: map['delivery_date'],
      notify: map['notify'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_client': idClient,
      'no': no,
      'status': status,
      'order_date': orderDate,
      'delivery_date': deliveryDate,
      'notify': notify == true ? 1 : 0,
    };
  }
}