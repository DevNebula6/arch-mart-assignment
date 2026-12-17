enum BookingStatus {
  requested('REQUESTED', 'Requested'),
  accepted('ACCEPTED', 'Accepted'),
  inProgress('IN_PROGRESS', 'In progress'),
  completed('COMPLETED', 'Completed'),
  declined('DECLINED', 'Declined'),
  cancelled('CANCELLED', 'Cancelled');

  const BookingStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  bool get isActive => this == accepted || this == inProgress;

  bool get isClosed =>
      this == completed || this == declined || this == cancelled;

  static BookingStatus fromApi(String value) {
    return values.firstWhere((status) => status.apiValue == value);
  }
}

enum BookingAction {
  accept('ACCEPT'),
  start('START'),
  complete('COMPLETE'),
  decline('DECLINE'),
  cancel('CANCEL');

  const BookingAction(this.apiValue);

  final String apiValue;
}

class Booking {
  const Booking({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.slotLabel,
    required this.areaName,
    required this.noteCode,
    required this.visitFeePaise,
    required this.status,
    required this.version,
  });

  final String id;
  final String serviceId;
  final String serviceName;
  final String slotLabel;
  final String areaName;
  final String? noteCode;
  final int visitFeePaise;
  final BookingStatus status;

  /// Goes up by one on every status change. Sent back with each action so the
  /// API can reject it if the booking has changed since we loaded it.
  final int version;

  /// The end of the booking ID, short enough to read out.
  String get cardNumber {
    return id.substring(id.length > 4 ? id.length - 4 : 0).toUpperCase();
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      serviceId: json['serviceId'],
      serviceName: json['serviceName'],
      slotLabel: json['slotLabel'],
      areaName: json['areaName'],
      noteCode: json['noteCode'],
      visitFeePaise: json['visitFeePaise'],
      status: BookingStatus.fromApi(json['status']),
      version: json['version'],
    );
  }
}
