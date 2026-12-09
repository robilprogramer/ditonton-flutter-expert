/// Base URL of the TMDB REST API.
const String tmdbBaseUrl = 'https://api.themoviedb.org/3';

/// Base URL used to render TMDB poster images.
const String baseImageUrl = 'https://image.tmdb.org/t/p/w500';

/// TMDB application key supplied at build time.
const String tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');
