class DeliveryLocation {
  final String state;
  final String lga;
  final String streetAddress;
  final bool isForSomeoneElse;
  final String? recipientName;
  final String? recipientPhone;
  final String? deliveryNotes;

  DeliveryLocation({
    required this.state,
    required this.lga,
    required this.streetAddress,
    this.isForSomeoneElse = false,
    this.recipientName,
    this.recipientPhone,
    this.deliveryNotes,
  });
}