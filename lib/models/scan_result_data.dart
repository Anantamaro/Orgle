class ScanGuideStep {
  final String title;
  final String description;

  const ScanGuideStep({required this.title, required this.description});

  factory ScanGuideStep.fromJson(Map<String, dynamic> json) {
    return ScanGuideStep(
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class ScanResultData {
  final String categoryTitle;
  final String summary;
  final List<ScanGuideStep> steps;
  final String extraOption;

  const ScanResultData({
    required this.categoryTitle,
    required this.summary,
    required this.steps,
    required this.extraOption,
  });

  factory ScanResultData.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['steps'] as List<dynamic>? ?? []);
    return ScanResultData(
      categoryTitle: (json['categoryTitle'] ?? 'Limbah Organik').toString(),
      summary: (json['summary'] ?? '').toString(),
      steps: rawSteps
          .map((e) => ScanGuideStep.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      extraOption: (json['extraOption'] ?? '').toString(),
    );
  }
}