import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tv_series/src/domain/entities/tv_series.dart';

/// Vertical list item showing a TV Series poster, rating and synopsis.
class TVSeriesCard extends StatelessWidget {
  const TVSeriesCard({super.key, required this.series});

  final TVSeries series;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.tvSeriesDetail,
          arguments: series.id,
        ),
        child: SizedBox(
          height: 132,
          child: Row(
            children: [
              TVSeriesPoster(series.posterPath, width: 92, height: 132),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        series.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: heading6,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star, color: mikadoYellow, size: 16),
                          const SizedBox(width: 4),
                          Text(series.voteAverage.toStringAsFixed(1)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              series.firstAirDate ?? 'Release date unavailable',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          series.overview.isEmpty
                              ? 'No synopsis available.'
                              : series.overview,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// TV Series poster with placeholders for missing, loading and broken
/// images.
class TVSeriesPoster extends StatelessWidget {
  const TVSeriesPoster(this.path, {super.key, this.width, this.height});

  final String? path;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    if (path == null || path.isEmpty) {
      return _placeholder(const Icon(Icons.tv, size: 36));
    }
    return CachedNetworkImage(
      imageUrl: '$baseImageUrl$path',
      width: width,
      height: height,
      fit: BoxFit.cover,
      placeholder: (_, _) =>
          _placeholder(const CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (_, _, _) =>
          _placeholder(const Icon(Icons.broken_image_outlined)),
    );
  }

  Widget _placeholder(Widget child) {
    return Container(
      width: width,
      height: height,
      color: Colors.black26,
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Poster with title and rating used in horizontal lists.
class TVSeriesPosterTile extends StatelessWidget {
  const TVSeriesPosterTile({
    super.key,
    required this.series,
    this.width = 138,
    this.replaceRoute = false,
    this.showRating = true,
  });

  final TVSeries series;
  final double width;
  final bool replaceRoute;
  final bool showRating;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: () => replaceRoute
            ? Navigator.pushReplacementNamed(
                context,
                AppRoutes.tvSeriesDetail,
                arguments: series.id,
              )
            : Navigator.pushNamed(
                context,
                AppRoutes.tvSeriesDetail,
                arguments: series.id,
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: TVSeriesPoster(series.posterPath, width: width),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              series.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (showRating) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.star, color: mikadoYellow, size: 14),
                  const SizedBox(width: 3),
                  Text(series.voteAverage.toStringAsFixed(1)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
