import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tv_series/src/presentation/bloc/tv_series_list/tv_series_list_bloc.dart';
import 'package:tv_series/src/presentation/widgets/tv_series_list_views.dart';

class TVSeriesSearchPage extends StatelessWidget {
  const TVSeriesSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search TV Series')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              textInputAction: TextInputAction.search,
              onChanged: (query) => context.read<SearchTVSeriesBloc>().add(
                SearchTVSeriesQueryChanged(query),
              ),
              decoration: const InputDecoration(
                hintText: 'Enter TV Series title',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Search Results',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TVSeriesListStateView(
                bloc: context.read<SearchTVSeriesBloc>(),
                initialMessage: 'Search TV Series by title.',
                emptyMessage: 'No results found.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
