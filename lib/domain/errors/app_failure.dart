import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_failure.freezed.dart';

@freezed
sealed class AppFailure with _$AppFailure {
  const factory AppFailure.storage({String? message}) = StorageFailure;
  const factory AppFailure.validation({String? field, String? message}) = ValidationFailure;
  const factory AppFailure.notFound({String? id}) = NotFoundFailure;
  const factory AppFailure.unknown({String? message}) = UnknownFailure;
}
