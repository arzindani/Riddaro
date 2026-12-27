class AppAssets {
  AppAssets._();

  static const brandIcon = 'assets/brand/riddaro-app-icon-1024.png';
  static const archiveIcon = 'assets/games/archive-128.png';
  static const rankingsIcon = 'assets/games/rankings-128.png';

  static String gameGlyph(String gameId) {
    switch (gameId.toLowerCase()) {
      case 'nova-squadron':
        return 'assets/games/nova-squadron-128.png';
      case 'duelwing':
      case 'skystrike':
        return 'assets/games/duelwing-128.png';
      case 'skybound':
        return 'assets/games/skybound-128.png';
      case 'snake':
        return 'assets/games/snake-128.png';
      case 'gridset':
        return 'assets/games/gridset-128.png';
      default:
        return 'assets/games/gridset-128.png';
    }
  }

  static const duelwingBackground = 'assets/duelwing/background.png';
  static const duelwingPuff = 'assets/duelwing/puff-small.png';
  static const duelwingBlue = 'assets/duelwing/plane-blue.png';
  static const duelwingGreen = 'assets/duelwing/plane-green.png';
  static const duelwingRed = 'assets/duelwing/plane-red.png';
  static const duelwingYellow = 'assets/duelwing/plane-yellow.png';
}
