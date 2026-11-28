-- GameConfig: constantes globales du jeu (une seule source de vérité).
return {
	SchemaVersion = 1, -- version du schéma de sauvegarde (migrations DataService)
	DataStoreName = "DFTWA_PlayerData_v1",
	LeaderboardPrefix = "DFTWA_LB_v1_",

	StartingCoins = 150,
	StartingGems = 5,
	StartingResearch = 0,
	StartingFood = { Carrot = 5, Apple = 3 },

	SaveInterval = 45,
	MaxRetries = 3,

	MaxAnimalsBase = 6,
	FeedCooldownBase = 1.2,
	InteractDistance = 14,
	MachineDistance = 18,

	IncomeTick = 5,
	BoardRefresh = 30,
	EventMinInterval = 150,
	EventMaxInterval = 300,

	MapHalfSize = 195, -- demi-taille de la zone de promenade (escapades)

	SecretZone = "secret",
	DangerZone = "danger",
}
