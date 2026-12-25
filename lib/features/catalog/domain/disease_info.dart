class DiseaseInfo {
  const DiseaseInfo({
    required this.id,
    required this.nameId,
    required this.nameEn,
    required this.scientificName,
    required this.category,
    required this.description,
    required this.symptoms,
    required this.actions,
    required this.references,
  });

  final String id;
  final String nameId;
  final String nameEn;
  final String scientificName;
  final String category;
  final String description;
  final List<String> symptoms;
  final List<String> actions;
  final List<String> references;
}
