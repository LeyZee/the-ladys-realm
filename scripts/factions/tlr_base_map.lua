-- tlr_base_map.lua : tout ce qui dépend de la carte, au même endroit. Une entrée par campagne (cm:get_campaign_name()).
-- Aucune clé de région ailleurs dans la base. Les listes vides disent « rien ici », elles évitent les erreurs de CA sur une campagne inconnue.
TLR_BASE.cartes = TLR_BASE.cartes or {};

TLR_BASE.cartes["saison_montfort_pilot"] = {
	-- missions d'objet de CA qui ne demandent aucun lieu : forge de niveau 2 pour Louen, une Waaagh pour Grom
	quetes = {"wh3_main_ie_qb_brt_louen_armour_of_brilliance", "wh3_main_ie_qb_grn_grom_lucky_banner"},
	-- Bretonnie : batailles finales de la guerre d'errance hors de notre carte, marquées comme déjà proposées
	sans_errance = {"wh_main_brt_bretonnia", "wh_main_brt_parravon", "wh_main_brt_artois"},
	-- Peaux-vertes : tribus sans Waaagh chez CA qui doivent l'avoir (Grom l'a déjà)
	waaagh = {},
	-- Hommes-bêtes : hardes ajoutées aux terres de sang et à la Ruine
	hardes = {},
	-- Norses : tribus ajoutées au pillage
	pillards = {},
	-- Nains : rancunes de départ (cible = valeur) et villes de culture naine
	-- proposé : la valeur compte pour CHAQUE ville et CHAQUE armée de la cible, donc Kemmler haut, Grom bas
	rancunes = {wh2_dlc11_vmp_the_barrow_legion = 180, wh2_dlc15_grn_broken_axe = 25},
	-- facultatif, quand des nains seront jouables : rancunes_seuil (5000 chez CA, 1500 proposé), rancunes_objectif (1000 chez CA, 300 proposé)
	villes_naines = {"saison_montfort_karak_ziflin", "saison_montfort_karak_azgaraz", "saison_montfort_blackstone_post"},
	-- Morts-vivants : qui suit la voie des nécromanciens ou des vampires ; repaires (vide = aucun, plutôt que ceux des Empires)
	necromanciens = {"wh2_dlc11_vmp_the_barrow_legion"},
	vampires = {},
	part_des_cadavres = 0.5,			-- seuils des technologies des « vampires » seulement : sans effet ici, Kemmler n'a pas ces verrous
	repaires = {},
	-- forteresses sans impôt ni ordre public, comme chez CA (I9)
	forteresses = {},
	-- technologies norses : lieu de CA absent -> le nôtre (clé de région)
	lieux_norses = {},
	-- rencontres en mer : points {x, y}
	mer = {},
};
