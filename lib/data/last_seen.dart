String lastSeenText(int? millis, {DateTime? now}) {
  if (millis == null) {
    return 'never seen';
  }

  final nowDt = now ?? DateTime.now();
  final then = DateTime.fromMillisecondsSinceEpoch(millis);
  final diff = nowDt.difference(then);

  if (diff.inMinutes < 1) {
    return 'just now';
  } else if (diff.inHours < 1) {
    return '${diff.inMinutes} min ago';
  } else if (diff.inDays < 1) {
    return '${diff.inHours} h ago';
  } else {
    return '${diff.inDays} d ago';
  }
}