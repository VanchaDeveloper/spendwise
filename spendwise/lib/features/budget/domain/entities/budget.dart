import 'package:equatable/equatable.dart';

class Budget extends Equatable {
  const Budget({required this.monthlyLimit});

  /// A limit of 0 means the user hasn't set a budget yet.
  final double monthlyLimit;

  bool get isSet => monthlyLimit > 0;

  @override
  List<Object?> get props => [monthlyLimit];
}
