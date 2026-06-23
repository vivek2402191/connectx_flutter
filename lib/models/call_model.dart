class CallModel {
  final int id;
  final int callerId;
  final int receiverId;
  final String callType;
  final String status;
  final String? startTime;
  final String? endTime;
  final int duration;
  final double cost;
  final String? callerName;
  final String? receiverName;

  CallModel({
    required this.id,
    required this.callerId,
    required this.receiverId,
    this.callType = 'audio',
    this.status = 'initiated',
    this.startTime,
    this.endTime,
    this.duration = 0,
    this.cost = 0.0,
    this.callerName,
    this.receiverName,
  });

  factory CallModel.fromJson(Map<String, dynamic> json) {
    return CallModel(
      id: json['id'] ?? 0,
      callerId: json['caller_id'] ?? 0,
      receiverId: json['receiver_id'] ?? 0,
      callType: json['call_type'] ?? 'audio',
      status: json['status'] ?? 'initiated',
      startTime: json['start_time'],
      endTime: json['end_time'],
      duration: json['duration'] ?? 0,
      cost: (json['cost'] ?? 0).toDouble(),
      callerName: json['caller_name'],
      receiverName: json['receiver_name'],
    );
  }

  String get durationDisplay {
    final mins = duration ~/ 60;
    final secs = duration % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String get statusDisplay {
    switch (status) {
      case 'initiated': return 'Connecting...';
      case 'ongoing': return 'In Progress';
      case 'completed': return 'Completed';
      case 'missed': return 'Missed';
      case 'rejected': return 'Rejected';
      default: return status;
    }
  }
}
