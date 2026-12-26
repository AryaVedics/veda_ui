// Pointing out a food on the list in Véda Allergy: rather once too often.

import 'package:flutter_test/flutter_test.dart';
import 'package:veda_ui/veda_ui.dart';

void main() {
  test('the food itself, and what is known to be made of it', () {
    for (final (food, text) in const [
      ('Peanuts', 'peanut butter'),
      ('Peanuts', '2 tbsp crushed peanuts'),
      ('peanut', 'Groundnut oil'),
      ('Milk', 'butter'),
      ('Dairy', 'Paneer, cubed'),
      ('Cow’s milk', 'double cream'),
      ('Lactose', 'whole milk'),
      ('Tree nuts', 'Cashews'),
      ('Nuts', 'peanuts'),
      ('Nuts', 'flaked almonds'),
      ('Wheat', 'plain flour'),
      ('Gluten', 'pearl barley'),
      ('Eggs', 'mayonnaise'),
      ('Shellfish', 'prawns'),
      ('Shrimp', 'king prawns'),
      ('Fish', 'smoked salmon'),
      ('Sesame', 'tahini'),
      ('Soy', 'firm tofu'),
      ('Mustard', 'Dijon mustard'),
      ('Kiwi', 'kiwi, sliced'),
      ('Milk', 'crème fraîche'),
      ('Milk', 'grilled halloumi'),
      ('Milk', 'brie'),
      ('Wheat', 'panko'),
      ('Wheat', 'lasagne sheets'),
      ('Wheat', 'penne'),
      ('Wheat', 'pita'),
      ('Sesame', 'hummus'),
      ('Peanuts', 'monkey nuts'),
      ('Fish', 'sea bass'),
      ('Sulphites', 'sulfites'),
      ('Sulfites', 'sulphur dioxide and sulphites'),
      ('Celery', 'celeriac'),
      ('Peanuts and eggs', 'egg yolk'),
      ('Milk', 'milk, nuts. Sugar, palm oil, hazelnuts, whey powder'),
      ('Coconut', 'coconut milk'),
      ('All dairy products', 'cheddar cheese'),
      // a butter chicken has butter in it, whatever comes before
      ('Milk', 'peanut butter cream'),
      // a label names the group
      ('Wheat', 'gluten, milk'),
      ('Wheat', 'cereals containing gluten'),
      ('Barley', 'gluten'),
      ('Almonds', 'nuts'),
      ('Cashew nuts', 'May contain traces of nuts'),
      ('Peanuts', 'mixed nuts'),
      ('Almonds', 'tree nuts'),
      ('Crab', 'crustaceans'),
      ('Prawns', 'shellfish'),
      ('Mussels', 'molluscs'),
      ('Salmon', 'fish'),
      ('Corn', 'maize starch'),
      ('Corn', 'cornflour'),
      ('Lentils', 'masoor dal'),
      ('Soya', 'lecithin'),
      // said to be free of one thing, not of the other
      ('Milk', 'dairy-free spread, milk'),
      ('Eggs', 'free range eggs'),
      ('Eggs', 'eggs, free range'),
      ('Eggs', 'eggs free range'),
    ]) {
      expect(namesFood(food, text), isTrue, reason: '$food in $text');
    }
  });

  test('not what only sounds like it', () {
    for (final (food, text) in const [
      ('Milk', 'coconut milk'),
      ('Milk', 'peanut butter'),
      ('Wheat', 'rice flour'),
      ('Eggs', 'eggplant'),
      ('Wheat', 'burger'),
      ('Milk', 'jalapeño'),
      ('Nuts', 'nutmeg'),
      ('Peanuts', 'peas'),
      ('Fish', 'chicken'),
      ('Coconut milk', 'whole milk'),
      ('', 'milk'),
      ('Almonds', 'pine nuts'),
      ('Crab', 'molluscs'),
      ('Peanuts', 'tree nuts and seeds'),
      ('Milk', 'dairy-free spread'),
      ('Peanuts', 'peanut-free'),
      ('Wheat', 'gluten-free'),
      ('Almonds', 'nut free'),
      ('Soya', 'sunflower lecithin'),
      ('allergy', 'milk'),
    ]) {
      expect(namesFood(food, text), isFalse, reason: '$food in $text');
    }
  });

  test('what an app is shown, and how it is said', () {
    final feed = {
      'kitchen_foods': [
        {'name': 'Peanuts', 'who': 'Asha'},
        {'name': 'Milk'},
        {'name': 3},
        'x',
      ],
    };
    final foods = foodsToMind(feed, 'kitchen_foods');
    expect(foods, hasLength(2));
    expect(foodsToMind(feed, 'pantry_foods'), isEmpty);
    expect(foodsToMind(null, 'kitchen_foods'), isEmpty);
    expect(foodsNamed(foods, ['peanut butter', 'rice', 'ghee', 'ghee']), [
      'Peanuts (Asha): peanut butter',
      'Milk: ghee',
    ]);
  });
}
