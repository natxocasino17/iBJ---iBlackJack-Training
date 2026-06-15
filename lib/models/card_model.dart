import 'dart:math';

enum Suit { spades, hearts, diamonds, clubs }

enum Rank {
  two, three, four, five, six, seven, eight, nine, ten,
  jack, queen, king, ace
}

class CardModel {
  final Suit suit;
  final Rank rank;
  bool isFaceUp;

  CardModel(this.suit, this.rank, {this.isFaceUp = true});

  int get value {
    switch (rank) {
      case Rank.two: return 2;
      case Rank.three: return 3;
      case Rank.four: return 4;
      case Rank.five: return 5;
      case Rank.six: return 6;
      case Rank.seven: return 7;
      case Rank.eight: return 8;
      case Rank.nine: return 9;
      case Rank.ten:
      case Rank.jack:
      case Rank.queen:
      case Rank.king: return 10;
      case Rank.ace: return 11;
    }
  }

  // Hi-Lo card counting value
  int get hiLoValue {
    switch (rank) {
      case Rank.two:
      case Rank.three:
      case Rank.four:
      case Rank.five:
      case Rank.six: return 1;
      case Rank.seven:
      case Rank.eight:
      case Rank.nine: return 0;
      case Rank.ten:
      case Rank.jack:
      case Rank.queen:
      case Rank.king:
      case Rank.ace: return -1;
    }
  }

  String get rankDisplay {
    switch (rank) {
      case Rank.ace: return 'A';
      case Rank.king: return 'K';
      case Rank.queen: return 'Q';
      case Rank.jack: return 'J';
      case Rank.ten: return '10';
      case Rank.nine: return '9';
      case Rank.eight: return '8';
      case Rank.seven: return '7';
      case Rank.six: return '6';
      case Rank.five: return '5';
      case Rank.four: return '4';
      case Rank.three: return '3';
      case Rank.two: return '2';
    }
  }

  String get suitSymbol {
    switch (suit) {
      case Suit.spades: return '♠';
      case Suit.hearts: return '♥';
      case Suit.diamonds: return '♦';
      case Suit.clubs: return '♣';
    }
  }

  bool get isRed => suit == Suit.hearts || suit == Suit.diamonds;

  bool get isTen =>
      rank == Rank.ten ||
      rank == Rank.jack ||
      rank == Rank.queen ||
      rank == Rank.king;

  bool get isAce => rank == Rank.ace;

  CardModel copyWith({bool? isFaceUp}) =>
      CardModel(suit, rank, isFaceUp: isFaceUp ?? this.isFaceUp);

  @override
  String toString() => '$rankDisplay${suitSymbol}';
}

class DeckShoe {
  static const int numDecks = 6;
  final List<CardModel> _cards = [];
  final Random _random = Random();

  DeckShoe() {
    _initialize();
  }

  void _initialize() {
    _cards.clear();
    for (int d = 0; d < numDecks; d++) {
      for (final suit in Suit.values) {
        for (final rank in Rank.values) {
          _cards.add(CardModel(suit, rank));
        }
      }
    }
    _shuffle();
  }

  void _shuffle() {
    for (int i = _cards.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final tmp = _cards[i];
      _cards[i] = _cards[j];
      _cards[j] = tmp;
    }
  }

  CardModel deal({bool faceUp = true}) {
    if (_cards.isEmpty) _initialize();
    final card = _cards.removeLast();
    card.isFaceUp = faceUp;
    return card;
  }

  int get remainingCards => _cards.length;

  double get decksRemaining => remainingCards / 52.0;

  // Penetration: percentage of shoe dealt
  double get penetration =>
      1.0 - (remainingCards / (numDecks * 52.0));

  // Reshuffle when ~75% penetration reached
  bool get needsReshuffle => penetration >= 0.75;

  void reshuffle() => _initialize();
}
