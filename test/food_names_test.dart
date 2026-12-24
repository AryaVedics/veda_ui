import 'package:flutter_test/flutter_test.dart';
import 'package:veda_ui/veda_ui.dart';

void main() {
  test('the same food under other words', () {
    for (final (a, b) in [
      ('2 large onions', 'Red onion'),
      ('cumin seeds', 'Jeera'),
      ('Tomatoes', 'tomato'),
      ('ground turmeric', 'Haldi'),
      ('Basmati rice', 'Rice'),
      ('garlic cloves', 'Garlic'),
      ('Cloves', 'laung'),
      ('green chillies', 'Chilli'),
      ('freshly ground black pepper', 'Pepper'),
      ('unsalted butter', 'Butter'),
      ('bay leaves', 'Bay leaf'),
      ('plain yoghurt', 'Dahi'),
      ('berries', 'berry'),
      ('white rice', 'Rice'),
      ('black mustard seeds', 'Mustard seeds'),
      ('dried oregano', 'Oregano'),
      ('dried red chillies', 'Dried chilli'),
      ('minced beef', 'Ground beef'),
      ('Saunf', 'fennel seeds'),
      ('ground cumin', 'Cumin'),
      ('green peas', 'Peas'),
      ('red kidney beans', 'Kidney beans'),
      ('fresh basil', 'Basil'),
      ('Spaghetti n.5', 'spaghetti'),
      ('米', '米'),
    ]) {
      expect(sameFood(a, b), isTrue, reason: '$a / $b');
      expect(sameFood(b, a), isTrue, reason: '$b / $a');
    }
  });

  test('a careful no', () {
    for (final (a, b) in [
      ('coconut milk', 'Milk'),
      ('peanut butter', 'Butter'),
      ('peas', 'peanuts'),
      ('tomato paste', 'Tomatoes'),
      ('brown sugar', 'Sugar'),
      ('green onions', 'Onions'),
      ('red pepper', 'Black pepper'),
      ('chilli powder', 'Baking powder'),
      ('black beans', 'Green beans'),
      ('red wine', 'White wine'),
      ('white rice', 'Brown rice'),
      ('black salt', 'Salt'),
      ('white chocolate', 'Chocolate'),
      ('red curry paste', 'Green curry paste'),
      ('coriander seeds', 'Fresh coriander'),
      ('mustard seeds', 'Mustard'),
      ('fennel seeds', 'Fennel'),
      ('ground beef', 'Beef'),
      ('ground almonds', 'Almonds'),
      ('dried chilli', 'Green chilli'),
      ('dried basil', 'Fresh basil'),
      ('dry milk', 'Milk'),
      ('', 'Rice'),
      ('2', '3'),
    ]) {
      expect(sameFood(a, b), isFalse, reason: '$a / $b');
    }
  });
}
