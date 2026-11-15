extends RefCounted
const Data = preload("res://Game/Scripts/CardSystem/CardCatalog.gd")

static func organize(cards: Array) -> void:
 # Keep basic/upgraded copies together, even when upgrading reduces energy cost.
 cards.sort_custom(func(a: String, b: String) -> bool:
  var left_id = a.trim_suffix("+")
  var right_id = b.trim_suffix("+")
  var left: Dictionary = Data.CARDS[left_id]
  var right: Dictionary = Data.CARDS[right_id]
  if (left.route == "neutral") != (right.route == "neutral"): return left.route == "neutral"
  var left_cost: int = 99 if left.cost < 0 else left.cost
  var right_cost: int = 99 if right.cost < 0 else right.cost
  if left_cost != right_cost: return left_cost < right_cost
  if left_id != right_id: return left.name < right.name if left.name != right.name else left_id < right_id
  return a < b)

static func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
 for i in range(items.size() - 1, 0, -1):
  var j = rng.randi_range(0, i)
  var temp = items[i]
  items[i] = items[j]
  items[j] = temp

static func draw(s: Dictionary, amount: int, limit: int, rng: RandomNumberGenerator) -> void:
 for _i in range(amount):
  if s.hand.size() >= limit: return
  if s.draw.is_empty():
   if s.discard.is_empty(): return
   s.draw = s.discard.duplicate()
   s.discard.clear()
   shuffle(s.draw, rng)
  s.hand.append(s.draw.pop_back())
