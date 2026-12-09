enum CatalogPlatformFilter {
  pc('pc'),
  playStation('playstation'),
  xbox('xbox'),
  nintendoSwitch('switch');

  const CatalogPlatformFilter(this.apiKey);

  final String apiKey;
}
