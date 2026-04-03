class OrderDAO {
  int? idClient;
  int? no;
  String? status;
  String? orderDate;
  String? deliveryDate;
  bool? notify;
  String? employeeEmail;
  double? total;

  OrderDAO({
    this.idClient,
    this.no,
    this.status,
    this.orderDate,
    this.deliveryDate,
    this.notify,
    this.employeeEmail,
    this.total,
  });

  factory OrderDAO.fromMap(Map<String, dynamic> map) {
    return OrderDAO(
      idClient: map['id_client'],
      no: map['no'],
      status: map['status'],
      orderDate: map['order_date'],
      deliveryDate: map['delivery_date'],
      notify: map['notify'] == 1,
      employeeEmail: map['employee_email'],
      total: map['total'] != null ? (map['total'] as num).toDouble() : null,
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
      'employee_email': employeeEmail,
      'total': total,
    };
  }
}