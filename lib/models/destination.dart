class Destination {
  final String name;
  final String capital;
  final String region;
  final int population;
  final String flagUrl;

  const Destination({
    required this.name,
    required this.capital,
    required this.region,
    required this.population,
    required this.flagUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'capital': capital,
      'region': region,
      'population': population,
      'flagUrl': flagUrl,
    };
  }

  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      name: map['name'] as String,
      capital: map['capital'] as String,
      region: map['region'] as String,
      population: (map['population'] as num).toInt(),
      flagUrl: map['flagUrl'] as String,
    );
  }

  factory Destination.fromJson(Map<String, dynamic> json) {
    final capitalValue = json['capital'];
    final capitalText =
        (capitalValue == null || capitalValue.toString().trim().isEmpty)
        ? 'N/A'
        : capitalValue.toString();

    final code = (json['alpha2Code'] ?? '').toString().toLowerCase();
    final flagUrl = 'https://flagcdn.com/w80/$code.png';

    return Destination(
      name: json['name'] ?? '',
      capital: capitalText,
      region: json['region'] ?? '',
      population: (json['population'] as num?)?.toInt() ?? 0,
      flagUrl: flagUrl,
    );
  }
}
