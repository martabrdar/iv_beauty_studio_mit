/// Vremenski interval (od – do), npr. zauzeto vreme tehničarke.
class TimeRange {
  final DateTime start;
  final DateTime end;

  const TimeRange(this.start, this.end);

  /// Da li se ovaj interval preklapa sa intervalom [otherStart, otherEnd).
  bool overlaps(DateTime otherStart, DateTime otherEnd) {
    return otherStart.isBefore(end) && otherEnd.isAfter(start);
  }

  factory TimeRange.fromJson(Map<String, dynamic> json) {
    return TimeRange(
      DateTime.parse(json['start']).toLocal(),
      DateTime.parse(json['end']).toLocal(),
    );
  }
}
