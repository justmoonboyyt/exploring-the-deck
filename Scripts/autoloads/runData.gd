extends Node
signal handChanged

const ROOMS := ["res://Scenes/stealthScreen.tscn", "res://Scenes/stealthScreen.tscn", "res://Scenes/shop.tscn", "res://Scenes/stealthScreen.tscn"]
const STARTER := {"res://Cards/distract.tres": 3, "res://Cards/stall.tres": 2, "res://Cards/quickstep.tres": 2, "res://Cards/strike.tres": 4, "res://Cards/guard.tres": 3}
const CARD_PATHS := ["res://Cards/distract.tres", "res://Cards/stall.tres", "res://Cards/quickstep.tres", "res://Cards/strike.tres", "res://Cards/guard.tres", "res://Cards/heavystrike.tres"]  # add more
const ITEM_PATHS := ["res://Items/leadboots.tres", "res://Items/silkshoes.tres", "res://Items/luckycoin.tres"]

var maxHp := 20
var hp := 20
var xp := 0
var level := 1
var xpToNext := 20
var money := 0
var pendingLevelups := 0
var roomIndex := 0
var baseStats := {}
var items: Array[ItemData] = []
var decks := {}
var hands := {}
var selectedCard: CardData = null
var defeatedEnemies: Array[String] = []
var cardPool: Array = []
var shopPool: Array = []

func _ready() -> void:
	for path in CARD_PATHS: cardPool.append(load(path))
	for path in ITEM_PATHS: shopPool.append(load(path))

func newRun() -> void:
	maxHp = 20; hp = 20; xp = 0; level = 1; xpToNext = 20; money = 0
	pendingLevelups = 0; roomIndex = 0; selectedCard = null
	baseStats = {"strength": 1, "stealth": 2, "agility": 1, "power": 1, "precision": 1, "luck": 1}
	items.clear(); defeatedEnemies.clear()
	decks = {"stealth": [], "combat": []}
	hands = {"stealth": [], "combat": []}
	for path in STARTER:
		var card : CardData = load(path)
		for i in STARTER[path]: decks[card.type].append(card)
	decks["stealth"].shuffle(); decks["combat"].shuffle()
	drawToFive("stealth"); drawToFive("combat")
	Main.playerDataList.clear(); Main.enemyTransformationList.clear()
	handChanged.emit()
	
func getStat(num: String) -> int:
	var v: int = baseStats[num]
	for it in items: v += it.get(num)
	return maxi(v, 0)

func drawToFive(type: String) -> void:
	while hands[type].size() < 5 and not decks[type].is_empty():
		hands[type].append(decks[type].pop_front())
		
func useCard(card: CardData) -> void:
	hands[card.type].erase(card)
	decks[card.type].push_back(card)
	selectedCard = null
	drawToFive(card.type)
	handChanged.emit()
	
func addCard(card: CardData) -> void:
	decks[card.type].push_back(card)
