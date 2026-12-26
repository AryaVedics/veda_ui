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
  'sulfite': 'sulphite',
  'sulfites': 'sulphite',
  'sulfur': 'sulphur',
  'metabisulfite': 'metabisulphite',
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

/// Every word of [name], in order, each in one form.
List<String> _allWords(String name) => [
  for (final w in name.toLowerCase().split(
    RegExp(r'[^\p{L}\p{M}]+', unicode: true),
  ))
    // a letter by itself ("No. 5 n") says nothing; one Chinese sign does
    if (w.isNotEmpty && !RegExp(r'^[a-z]$').hasMatch(w))
      ...(_alsoCalled[_one(w)] ?? _one(w)).split(' '),
];

/// The words of [name] that say what food it is.
Set<String> foodWords(String name) {
  final all = _allWords(name);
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

// ------------------------------------------------------ foods to look out for

/// Foods that name another one: whoever minds milk minds butter and paneer.
/// Each begins with the words it is looked up by. It errs on the side of
/// pointing something out, and it is never complete.
const _namesToo = [
  (
    ['milk', 'dairy', 'lactose'],
    [
      'milk', 'dairy', 'lactose', 'butter', 'ghee', 'cheese', 'paneer', //
      'cream', 'yogurt', 'lassi', 'raita', 'kheer', 'khoya', 'mawa', 'malai',
      'rabri', 'whey', 'casein', 'caseinate', 'buttermilk', 'chaas', 'kefir',
      'custard', 'mozzarella', 'cheddar', 'parmesan', 'feta', 'ricotta',
      'mascarpone', 'crème', 'creme', 'fraîche', 'fraiche', 'brie', 'gouda', //
      'camembert', 'halloumi', 'gruyere', 'gruyère', 'emmental', 'edam',
      'pecorino', 'provolone', 'burrata', 'gorgonzola', 'roquefort', 'stilton',
      'quark', 'skyr',
    ],
  ),
  (['egg'], ['egg', 'mayonnaise', 'mayo', 'meringue', 'albumen', 'albumin']),
  (
    ['peanut', 'groundnut'],
    [
      'peanut', 'groundnut', 'arachis', 'satay', 'moongphali', 'mungfali', //
      'monkey nut',
    ],
  ),
  (
    ['tree nut'],
    [
      'nut', 'almond', 'cashew', 'walnut', 'pistachio', 'hazelnut', 'pecan', //
      'macadamia', 'chestnut', 'badam', 'kaju', 'akhrot', 'pista', 'marzipan',
      'praline', 'frangipane', 'nutella',
    ],
  ),
  (
    ['wheat'],
    [
      'wheat', 'flour', 'maida', 'atta', 'suji', 'sooji', 'rava', 'semolina', //
      'bread', 'breadcrumb', 'pasta', 'spaghetti', 'macaroni', 'noodle',
      'vermicelli', 'udon', 'ramen', 'couscous', 'bulgur', 'seitan', 'naan',
      'roti', 'chapati', 'paratha', 'tortilla', 'pastry', 'filo', 'phyllo',
      'biscuit', 'cracker', 'cake', 'durum', 'spelt', 'farro', 'soy sauce',
      'panko', 'lasagne', 'lasagna', 'penne', 'fusilli', 'linguine', //
      'tagliatelle', 'fettuccine', 'rigatoni', 'farfalle', 'orzo', 'ravioli',
      'tortellini', 'cannelloni', 'gnocchi', 'pita', 'pitta', 'baguette',
      'ciabatta', 'focaccia', 'sourdough', 'bagel', 'croissant', 'brioche',
      'crouton',
      'bun',
      'pizza',
      'puri',
      'poori',
      'kulcha',
      'bhatura',
      'freekeh',
    ],
  ),
  (
    ['soy', 'soya', 'soybean'],
    [
      'soy',
      'soya',
      'soybean',
      'tofu',
      'tempeh',
      'miso',
      'edamame',
      'tamari', //
      'natto', 'lecithin',
    ],
  ),
  (
    ['fish'],
    [
      'fish', 'salmon', 'tuna', 'cod', 'haddock', 'sardine', 'anchovy', //
      'mackerel', 'trout', 'tilapia', 'hilsa', 'rohu', 'pomfret', 'herring',
      'halibut', 'snapper', 'surimi', 'caviar', 'worcestershire', 'bass', //
      'sole', 'plaice', 'monkfish', 'swordfish', 'catfish', 'eel', 'kipper',
      'whitebait', 'basa', 'surmai', 'bream', 'pollock',
    ],
  ),
  (['shrimp', 'prawn'], ['shrimp', 'prawn', 'scampi', 'crustacean']),
  (
    ['shellfish', 'seafood'],
    [
      'shellfish', 'seafood', 'crustacean', 'mollusc', 'mollusk', 'shrimp', //
      'prawn', 'scampi', 'crab', 'lobster', 'crayfish', 'langoustine',
      'mussel', 'clam', 'oyster', 'scallop', 'squid', 'calamari', 'octopus',
    ],
  ),
  (
    ['sesame'],
    [
      'sesame', 'tahini', 'til', 'gingelly', 'halva', 'halwa', 'hummus', //
      'houmous', 'dukkah',
    ],
  ),
  (['mustard'], ['mustard', 'sarson', 'dijon']),
  (
    ['sulphite', 'sulphur dioxide'],
    ['sulphite', 'sulphur dioxide', 'metabisulphite'],
  ),
  (['celery'], ['celery', 'celeriac']),
  (
    ['chickpea'],
    ['chickpea', 'besan', 'gram flour', 'hummus', 'falafel', 'chana', 'chole'],
  ),
];

/// What a label may say for a food, when it names only the group. Of a group in
/// [alone], such as "nuts", the word has to be all that is said: "pine nuts"
/// says nothing of almonds.
const _groups = [
  (
    of: [
      'wheat', 'flour', 'bread', 'pasta', 'semolina', 'spelt', 'barley', //
      'rye', 'malt', 'durum', 'farro',
    ],
    says: ['gluten'],
    alone: <String>[],
  ),
  (
    of: [
      'almond', 'cashew', 'walnut', 'pistachio', 'hazelnut', 'pecan', //
      'macadamia', 'brazil', 'tree nut', 'badam', 'kaju', 'akhrot', 'pista',
      'peanut', 'groundnut',
    ],
    says: <String>[],
    alone: ['nut'],
  ),
  (
    of: [
      'almond', 'cashew', 'walnut', 'pistachio', 'hazelnut', 'pecan', //
      'macadamia', 'brazil', 'badam', 'kaju', 'akhrot', 'pista',
    ],
    says: ['tree nut'],
    alone: <String>[],
  ),
  (
    of: [
      'shrimp', 'prawn', 'scampi', 'crab', 'lobster', 'crayfish', //
      'langoustine',
    ],
    says: ['crustacean', 'shellfish', 'seafood'],
    alone: <String>[],
  ),
  (
    of: [
      'mussel', 'clam', 'oyster', 'scallop', 'squid', 'calamari', 'octopus', //
    ],
    says: ['mollusc', 'mollusk', 'shellfish', 'seafood'],
    alone: <String>[],
  ),
  (
    of: [
      'salmon', 'tuna', 'cod', 'haddock', 'sardine', 'anchovy', 'mackerel', //
      'trout', 'tilapia', 'hilsa', 'rohu', 'pomfret', 'herring', 'halibut',
      'snapper', 'bass', 'plaice', 'monkfish', 'swordfish', 'catfish', 'eel',
      'bream', 'pollock',
    ],
    says: ['fish', 'seafood'],
    alone: <String>[],
  ),
  (
    of: ['corn', 'maize'],
    says: [
      'corn', 'maize', 'cornflour', 'cornstarch', 'cornmeal', 'polenta', //
      'popcorn', 'sweetcorn', 'makki',
    ],
    alone: <String>[],
  ),
  (
    of: ['lentil', 'dal', 'daal', 'dhal'],
    says: ['lentil', 'dal', 'daal', 'dhal', 'masoor', 'toor', 'arhar'],
    alone: <String>[],
  ),
];

/// Words around a group on a label that name no food of their own.
const _labelWords = {
  'contain', 'containing', 'may', 'trace', 'other', 'mixed', 'tree', 'all', //
  'cereal', 'product',
};

/// "Coconut milk" is no milk and "rice flour" no wheat, when that is all the
/// name says.
const _otherAfter = {
  'milk', 'butter', 'cream', 'yogurt', 'cheese', 'flour', 'noodle', 'pasta', //
  'vermicelli', 'tortilla', 'cake', 'cracker', 'bread',
  'lecithin',
};
const _plants = {
  'coconut', 'almond', 'soy', 'soya', 'oat', 'rice', 'cashew', 'peanut', //
  'hazelnut', 'pea', 'hemp', 'cocoa', 'shea', 'apple', 'corn', 'maize',
  'chickpea', 'gram', 'potato', 'tapioca', 'buckwheat', 'jowar', 'bajra',
  'ragi', 'sorghum', 'millet', 'glass', 'nut', 'sunflower', 'rapeseed',
  'canola',
};
const _plantMilk = {'coconut', 'almond', 'soy', 'soya', 'oat', 'rice'};

bool _saysIt(List<String> words, List<String> wanted) {
  if (!wanted.every(words.contains)) return false;
  // "peanut-free", but not "free range eggs" or "eggs, free range"
  bool free(int i) =>
      i + 1 < words.length &&
      words[i + 1] == 'free' &&
      !(i + 2 < words.length && words[i + 2] == 'range');
  final last = wanted.last;
  if ([
    for (final (i, w) in words.indexed)
      if (w == last) free(i),
  ].every((f) => f)) {
    return false;
  }
  if (wanted.length > 1 || !_otherAfter.contains(wanted.first)) return true;
  for (final (i, w) in words.indexed) {
    if (w != wanted.first) continue;
    final other =
        i > 0 && i == words.length - 1 && _plants.contains(words[i - 1]);
    if (!other) return true;
  }
  return false;
}

final _lookOut = <String, List<List<String>>>{};
final _lookOutAlone = <String, Set<String>>{};

/// The groups that name [food] only when nothing else is said: "nuts".
Set<String> _aloneFor(String food) {
  final words = _allWords(food);
  return _lookOutAlone[food] ??= {
    for (final g in _groups)
      if (g.of.any((f) => _allWords(f).every(words.contains))) ...g.alone,
  };
}

/// What to look for when someone minds [food]: the food itself, and the foods
/// known to be made of it. "Peanuts and eggs" is both.
List<List<String>> _wantedFor(String food) => _lookOut[food] ??= [
  for (final part in food.toLowerCase().split(
    RegExp(r'[,;/&+()]|\band\b|\bor\b'),
  ))
    ..._wantedPart([
      for (final w in _allWords(part))
        if (!_describing.contains(w) &&
            !const {
              'all',
              'any',
              'allergy',
              'allergic',
              'to',
              'product',
              'cow',
            }.contains(w))
          w,
    ]),
];

List<List<String>> _wantedPart(List<String> words) {
  if (words.isEmpty) return const [];
  bool has(String key) => _allWords(key).every(words.contains);
  final plant = words.any(_plantMilk.contains) && words.contains('milk');
  // "nuts" may be peanuts, tree nuts or both
  final nuts = words.contains('nut') && !words.contains('tree');
  return [
    words,
    if (!plant)
      for (final g in _groups)
        if (g.of.any(has))
          for (final f in g.says) _allWords(f),
    if (!plant)
      for (final (keys, foods) in _namesToo)
        if (keys.any(has) ||
            nuts && (keys.contains('peanut') || keys.contains('tree nut')))
          for (final f in foods) _allWords(f),
    if (has('gluten') || has('celiac') || has('coeliac')) ...[
      for (final (keys, foods) in _namesToo)
        if (keys.contains('wheat'))
          for (final f in foods) _allWords(f),
      for (final f in const ['barley', 'rye', 'malt', 'beer', 'gluten']) [f],
    ],
  ];
}

/// Whether [text], an ingredient or what a packet lists, names [food] or
/// something known to be made of it. It looks at words only: false never means
/// that the food is not in it, and no app may say so.
bool namesFood(String food, String text) {
  final wanted = _wantedFor(food);
  if (wanted.isEmpty) return false;
  final alone = _aloneFor(food);
  return text
      .split(RegExp(r'[,;:.()\[\]\n]'))
      .map(_allWords)
      .any(
        (words) =>
            wanted.any((w) => _saysIt(words, w)) ||
            alone.any(
              (a) =>
                  words.contains(a) &&
                  words.every(
                    (w) =>
                        w == a ||
                        _labelWords.contains(w) ||
                        _describing.contains(w) && w != 'free',
                  ),
            ),
      );
}

/// A food on someone's list in Véda Allergy, and whose; [who] is empty while
/// there is only one person there.
typedef FoodToMind = ({String name, String who});

/// The foods Véda Allergy shows an app, under that app's own [key].
List<FoodToMind> foodsToMind(Map<String, Object?>? feed, String key) => [
  if (feed?[key] case final List list)
    for (final j in list)
      if (j is Map)
        if (j['name'] case final String name when name.trim().isNotEmpty)
          (
            name: name.trim(),
            who: j['who'] is String ? (j['who'] as String).trim() : '',
          ),
];

/// "Peanuts (Asha): peanut butter": each food of [foods] that something in
/// [names] names, with what named it. Empty says nothing about what is in them.
List<String> foodsNamed(List<FoodToMind> foods, Iterable<String> names) => [
  for (final f in foods)
    if ([
          for (final n in names)
            if (namesFood(f.name, n)) n,
        ]
        case final found when found.isNotEmpty)
      '${f.name}${f.who.isEmpty ? '' : ' (${f.who})'}: ${{...found}.take(6).join(', ')}',
];
