import 'package:tv_series/src/data/models/tv_series_model.dart';
import 'package:equatable/equatable.dart';

class TVSeriesResponse extends Equatable {
  const TVSeriesResponse({required this.tvSeries});

  final List<TVSeriesModel> tvSeries;

  factory TVSeriesResponse.fromJson(Map<String, dynamic> json) {
    final results = json['results'] as List<dynamic>? ?? const [];
    return TVSeriesResponse(
      tvSeries: results
          .whereType<Map<String, dynamic>>()
          .map(TVSeriesModel.fromJson)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [tvSeries];
}
