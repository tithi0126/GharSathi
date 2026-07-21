class BookingRequest {
  final String id;
  final String serviceType; // e.g., "Cleaning"
  final Map<String, dynamic> answers; // e.g., {"houseType": "Apartment", "bathrooms": 2}
  final String status; // "pending", "assigned", "completed"
  final Map<String, String>? assignedWorker; // {"name": "...", "photoUrl": "...", "experience": "..."}
  final DateTime dateTime;
  final double estimatedPrice;

  BookingRequest({
    required this.id,
    required this.serviceType,
    required this.answers,
    required this.status,
    this.assignedWorker,
    required this.dateTime,
    required this.estimatedPrice,
  });

  BookingRequest copyWith({
    String? status,
    Map<String, String>? assignedWorker,
  }) {
    return BookingRequest(
      id: id,
      serviceType: serviceType,
      answers: answers,
      status: status ?? this.status,
      assignedWorker: assignedWorker ?? this.assignedWorker,
      dateTime: dateTime,
      estimatedPrice: estimatedPrice,
    );
  }
}
