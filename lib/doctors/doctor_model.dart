enum DoctorType { all, specialist, consultant, professor, eConsult }

class Doctor {
  final String id;
  final String name;
  final String title;
  final DoctorType type;
  final double price;
  final String avatarUrl;
  final double rating;
  final int ratingCount;
  final String waitTime;
  final String availabilityText;
  final List<ScheduleDay> schedule;
  final List<Review> reviews;
  final String departmentId;
  final String? description; // جديد، اختياري
  final String? phone; // جديد، اختياري

  Doctor({
    required this.id,
    required this.name,
    required this.title,
    required this.type,
    required this.price,
    required this.avatarUrl,
    required this.rating,
    required this.ratingCount,
    required this.waitTime,
    required this.availabilityText,
    required this.schedule,
    required this.reviews,
    required this.departmentId,
    this.description,
    this.phone,
  });
}

class ScheduleDay {
  final String label;
  final bool hasSlots;
  final List<String> slots;

  ScheduleDay({
    required this.label,
    required this.hasSlots,
    required this.slots,
  });
}

class Review {
  final String author;
  final double rating;
  final String text;
  final DateTime date;

  Review({
    required this.author,
    required this.rating,
    required this.text,
    required this.date,
  });
}
