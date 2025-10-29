
class Student {
  final String nrp;
  final String name;
  final String program;
  final String bio;
  final String photoUrl;

  Student({
    required this.nrp,
    required this.name,
    required this.program,
    required this.bio,
    required this.photoUrl,
  });

  Map<String, dynamic> toJson() => {
        'nrp': nrp,
        'name': name,
        'program': program,
        'bio': bio,
        'photoUrl': photoUrl,
      };

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        nrp: json['nrp'] ?? '',
        name: json['name'] ?? '',
        program: json['program'] ?? '',
        bio: json['bio'] ?? '',
        photoUrl: json['photoUrl'] ?? '',
      );
}
