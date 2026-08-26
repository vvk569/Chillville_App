import '../models/topping.dart';

const List<String> toppingGroupOrder = [
  'Popping Boba',
  'Jelly',
  'Clouds',
  'Milk',
  'Others',
];

const List<Topping> toppings = [
  // ── Popping Boba ────────────────────────────────────────────────────────
  Topping(id: 'topping-popping-strawberry', name: 'Strawberry', group: 'Popping Boba', priceInCents: 97),
  Topping(id: 'topping-popping-passion-fruit', name: 'Passion Fruit', group: 'Popping Boba', priceInCents: 97),
  Topping(id: 'topping-popping-peach', name: 'Peach', group: 'Popping Boba', priceInCents: 97),
  Topping(id: 'topping-popping-pineapple', name: 'Pineapple', group: 'Popping Boba', priceInCents: 97),
  Topping(id: 'topping-popping-lychee', name: 'Lychee', group: 'Popping Boba', priceInCents: 97),

  // ── Jelly ───────────────────────────────────────────────────────────────
  Topping(id: 'topping-jelly-rainbow', name: 'Rainbow', group: 'Jelly', priceInCents: 89),
  Topping(id: 'topping-jelly-mango', name: 'Mango', group: 'Jelly', priceInCents: 89),
  Topping(id: 'topping-jelly-strawberry-hearts', name: 'Strawberry Hearts', group: 'Jelly', priceInCents: 89),

  // ── Clouds ──────────────────────────────────────────────────────────────
  Topping(id: 'topping-cloud-cheese', name: 'Cheese Cloud', group: 'Clouds', priceInCents: 119),
  Topping(id: 'topping-cloud-salt-cheese-foam', name: 'Salt Cheese Foam', group: 'Clouds', priceInCents: 119),
  Topping(id: 'topping-cloud-matcha-cheese-foam', name: 'Matcha Cheese Foam', group: 'Clouds', priceInCents: 119),

  // ── Milk ────────────────────────────────────────────────────────────────
  Topping(id: 'topping-milk-oat', name: 'Oat Milk', group: 'Milk', priceInCents: 100),
  Topping(id: 'topping-milk-almond', name: 'Almond Milk', group: 'Milk', priceInCents: 100),

  // ── Others ──────────────────────────────────────────────────────────────
  Topping(id: 'topping-other-no-ice', name: 'No Ice', group: 'Others', priceInCents: 89),
  Topping(id: 'topping-other-tapioca-boba', name: 'Tapioca Boba', group: 'Others', priceInCents: 89),
  Topping(id: 'topping-other-crystal-boba', name: 'Crystal Boba', group: 'Others', priceInCents: 89),
];

Topping? toppingById(String id) {
  try {
    return toppings.firstWhere((t) => t.id == id);
  } catch (_) {
    return null;
  }
}
