class Cafe {
  final String name;
  final double lat;
  final double lng;

  const Cafe({
    required this.name,
    required this.lat,
    required this.lng,
  });
}

const List<Cafe> nearbyCafes = [
  Cafe(name: 'Cilantro - Korba', lat: 30.0623, lng: 31.2759),
  Cafe(name: 'Starbucks - Citystars', lat: 30.0587, lng: 31.3194),
  Cafe(name: 'Costa Coffee - Heliopolis', lat: 30.0857, lng: 31.3192),
  Cafe(name: 'Espresso Lab - Zamalek', lat: 30.0606, lng: 31.2205),
  Cafe(name: 'Bean Bros - Nasr City', lat: 30.0347, lng: 31.3389),
];