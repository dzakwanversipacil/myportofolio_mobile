import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Work or organizational experience synchronized with the Django REST
/// Framework API (`/api/v1/experience/`).
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.organization,
    required this.description,
    this.startDate,
    this.endDate,
    this.imageUrl = '',
    this.id,
    this.loveCount = 0,
    this.isLoved = false,
    this.lovedByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  @JsonKey(defaultValue: '')
  final String organization;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
  @JsonKey(defaultValue: '')
  final String imageUrl;

  // Computed by the serializer on the server, so never sent on POST.
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int loveCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isLoved;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String lovedByNames;

  bool get isOngoing => endDate == null;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
