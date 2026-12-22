import 'package:equatable/equatable.dart';

enum SummaryStatus { initial, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.initial,
    this.summary,
    this.summaryUpdatedAt,
    this.errorMessage,
  });

  final SummaryStatus status;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, summary, summaryUpdatedAt, errorMessage];
}
