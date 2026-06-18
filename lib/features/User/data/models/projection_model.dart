class ProjectionRequestModel {
  const ProjectionRequestModel({
    required this.userId,
    required this.imagePath,
    this.duration,
    this.resolution,
    this.tier,
  });

  final String userId;
  final String imagePath;
  final String? duration;
  final String? resolution;
  final String? tier;
}

class ProjectionViewModel {
  // Define the response model if there is one.
  // For now, I'll assume it's a simple success message.
  const ProjectionViewModel({
    required this.success,
    this.message,
  });

  final bool success;
  final String? message;

  factory ProjectionViewModel.fromJson(Map<String, dynamic> json) {
    return ProjectionViewModel(
      success: json['success'] ?? false,
      message: json['message'],
    );
  }
}
