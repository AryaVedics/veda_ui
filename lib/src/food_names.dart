// Whether two names mean the same food, for Véda Pantry's shelves and Véda
// Kitchen's ingredients: "2 large onions" and "Red onion", "Jeera" and "cumin
// seeds". It compares whole words and is careful: "coconut milk" is not milk
// and "peanut butter" is not butter. What it cannot tell counts as different.

/// Words that say which one, or what was done to it, not what it is.
const _describing = {
  'a', 'an', 'the', 'of', 'and', 'or', 'some', 'large', 'small', 'medium', //
  'big', 'ripe', 'fresh', 'freshly', 'finely', 'roughly', 'thinly', 'coarsely',
  'chopped', 'diced', 'sliced', 'peeled', 'grated', 'minced', 'crushed',
  'whole', 'raw', 'organic', 'plain', 'fine', 'coarse', 'pure', 'basmati',
  'long', 'grain', 'unsalted', 'salted', 'free', 'range', 'pack', 'packet',
  'bag', 'cooked', 'clove', 'piece', 'stick',
};

/// Colours and forms that make another food (red and white wine, fennel and
/// fennel seeds, basil and dried basil), and the foods of which they do not.
const _tellsApart = {
  'red': {
    'onion', 'chilli', 'potato', 'tomato', 'apple', 'kidney', 'radish', //
  },
  'green': {'chilli', 'cardamom', 'pea', 'apple', 'okra', 'lettuce'},
  'white': {
    'onion', 'potato', 'rice', 'sugar', 'flour', 'bread', 'egg', 'salt', //
    'sesame', 'poppy', 'mushroom',
  },
  'brown': {'onion', 'egg', 'mustard'},
  'yellow': {'onion', 'potato', 'mustard', 'corn'},
  'black': {'tea', 'mustard', 'poppy'},
  'golden': {'onion', 'potato', 'raisin', 'apple'},
  'seed': {
    'cumin', 'sesame', 'poppy', 'nigella', 'caraway', 'chia', 'flax', //
    'linseed', 'ajwain', 'cardamom',
  },
  'dried': {
    'oregano', 'thyme', 'bay', 'pasta', 'spaghetti', 'noodle', 'lentil', //
    'dal', 'bean', 'chickpea', 'raisin', 'date', 'cranberry', 'yeast', 'wine',
    'sherry', 'seed', 'cinnamon', 'cumin', 'turmeric',
  },
};

const _meats = {
  'beef', 'pork', 'lamb', 'mutton', 'chicken', 'turkey', 'meat', 'veal', //
};

/// Foods that are another thing once ground; a spice stays what it is.
const _otherOnceGround = {
  ..._meats, 'coriander', 'almond', 'ginger', 'mustard', 'fennel', 'rice', //
};

/// The same food under another name, each in the form [_one] leaves.
const _alsoCalled = {
  'jeera': 'cumin',
  'zeera': 'cumin',
  'haldi': 'turmeric',
  'elaichi': 'cardamom',
  'dalchini': 'cinnamon',
  'laung': 'clove',
  'chawal': 'rice',
  'saunf': 'fennel seed',
  'pudina': 'mint',
  'namak': 'salt',
  'doodh': 'milk',
  'dahi': 'yogurt',
  'yoghurt': 'yogurt',
  'curd': 'yogurt',
  'pyaz': 'onion',
  'aloo': 'potato',
  'adrak': 'ginger',
  'lehsun': 'garlic',
  'garbanzo': 'chickpea',
  'cilantro': 'coriander',
  'dhania': 'coriander',
  'aubergine': 'eggplant',
  'courgette': 'zucchini',
  'daal': 'dal',
  'dry': 'dried',
};

const _irregular = {
  'chillies': 'chilli',
  'chilies': 'chilli',
  'chili': 'chilli',
  'chile': 'chilli',
  'leaves': 'leaf',
  'loaves': 'loaf',
};

String _one(String w) {
  final odd = _irregular[w];
  if (odd != null) return odd;
  if (w.length > 4 && w.endsWith('oes')) return w.substring(0, w.length - 2);
  if (w.length > 4 && w.endsWith('ies')) {
    return '${w.substring(0, w.length - 3)}y';
  }
  if (w.length > 3 && w.endsWith('s') && !w.endsWith('ss')) {
    return w.substring(0, w.length - 1);
  }
  return w;
}

/// The words of [name] that say what food it is.
Set<String> foodWords(String name) {
  final all = [
    for (final w in name.toLowerCase().split(
      RegExp(r'[^\p{L}\p{M}]+', unicode: true),
    ))
      // a letter by itself ("No. 5 n") says nothing; one Chinese sign does
      if (w.isNotEmpty && !RegExp(r'^[a-z]$').hasMatch(w))
        ...(_alsoCalled[_one(w)] ?? _one(w)).split(' '),
  ];
  final words = {...all};
  if (words.any(_meats.contains) &&
      words.intersection(const {'minced', 'mince'}).isNotEmpty) {
    words
      ..removeAll(const {'minced', 'mince'})
      ..add('ground');
  }
  final foods = words
      .where(
        (w) =>
            !_describing.contains(w) &&
            !_tellsApart.containsKey(w) &&
            w != 'ground',
      )
      .toSet();
  // nothing but describing words ("cloves", "black seeds"): they are the name
  if (foods.isEmpty) return words;
  bool apart(String w) => w == 'ground'
      ? foods.any(_otherOnceGround.contains)
      : _tellsApart[w]?.intersection(foods).isEmpty ?? false;
  return {...foods, ...words.where(apart)};
}

/// Whether [a] and [b] name the same food.
bool sameFood(String a, String b) => sameFoodWords(foodWords(a), foodWords(b));

/// The same, for words already worked out with [foodWords].
bool sameFoodWords(Set<String> x, Set<String> y) {
  if (x.isEmpty || y.isEmpty) return false;
  if (x.length == y.length) return x.containsAll(y);
  // "pepper" alone in a recipe is black pepper
  bool plain(Set<String> w) => w.length == 1 && w.first == 'pepper';
  bool black(Set<String> w) =>
      w.length == 2 && w.contains('pepper') && w.contains('black');
  return plain(x) && black(y) || plain(y) && black(x);
}
