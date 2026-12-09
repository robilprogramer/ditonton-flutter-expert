import 'dart:convert';

import 'package:core/core.dart';
import 'package:tv_series/src/data/datasources/tv_series_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../json_reader.dart';

void main() {
  group('TV Series remote data source', () {
    test('requests airing today TV Series', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/3/tv/airing_today');
        expect(request.url.queryParameters['api_key'], tmdbApiKey);
        return http.Response(readJson('dummy_data/tv_series.json'), 200);
      });
      final source = TVSeriesRemoteDataSourceImpl(client: client);

      final result = await source.getAiringTodayTVSeries();

      expect(result.single.name, 'Game of Thrones');
      client.close();
    });

    test('requests popular TV Series', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/3/tv/popular');
        return http.Response(readJson('dummy_data/tv_series.json'), 200);
      });
      final source = TVSeriesRemoteDataSourceImpl(client: client);

      expect((await source.getPopularTVSeries()).single.id, 1399);
      client.close();
    });

    test('requests top rated TV Series', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/3/tv/top_rated');
        return http.Response(readJson('dummy_data/tv_series.json'), 200);
      });
      final source = TVSeriesRemoteDataSourceImpl(client: client);

      expect((await source.getTopRatedTVSeries()).single.id, 1399);
      client.close();
    });

    test('requests TV Series detail', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/3/tv/1399');
        return http.Response(readJson('dummy_data/tv_series_detail.json'), 200);
      });
      final source = TVSeriesRemoteDataSourceImpl(client: client);

      expect((await source.getTVSeriesDetail(1399)).name, 'Game of Thrones');
      client.close();
    });

    test('requests TV Series recommendations', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/3/tv/1399/recommendations');
        return http.Response(readJson('dummy_data/tv_series.json'), 200);
      });
      final source = TVSeriesRemoteDataSourceImpl(client: client);

      expect((await source.getTVSeriesRecommendations(1399)).single.id, 1399);
      client.close();
    });

    test(
      'encodes search query and requests the remote search endpoint',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/3/search/tv');
          expect(request.url.queryParameters['query'], 'Breaking Bad & More');
          return http.Response(readJson('dummy_data/tv_series.json'), 200);
        });
        final source = TVSeriesRemoteDataSourceImpl(client: client);

        expect(
          (await source.searchTVSeries('Breaking Bad & More')).single.name,
          'Game of Thrones',
        );
        client.close();
      },
    );

    test('requests selected season and its episode list', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/3/tv/1399/season/1');
        return http.Response(readJson('dummy_data/tv_season.json'), 200);
      });
      final source = TVSeriesRemoteDataSourceImpl(client: client);

      final result = await source.getTVSeasonDetails(1399, 1);

      expect(result.episodes, hasLength(2));
      client.close();
    });

    test('throws ServerException for unsuccessful HTTP responses', () async {
      final client = MockClient((_) async => http.Response('Not Found', 404));
      final source = TVSeriesRemoteDataSourceImpl(client: client);

      await expectLater(
        source.getPopularTVSeries(),
        throwsA(isA<ServerException>()),
      );
      client.close();
    });

    test(
      'throws ServerException when the JSON root is not an object',
      () async {
        final client = MockClient(
          (_) async => http.Response(json.encode(['not', 'an', 'object']), 200),
        );
        final source = TVSeriesRemoteDataSourceImpl(client: client);

        await expectLater(
          source.getPopularTVSeries(),
          throwsA(isA<ServerException>()),
        );
        client.close();
      },
    );
  });
}
