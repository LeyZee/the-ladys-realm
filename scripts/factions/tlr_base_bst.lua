-- tlr_base_bst.lua : Hommes-bêtes (Morghur, Khorok, Châlons, puis Têtes de cerf et Harrowmaw).
-- La bataille finale de la Ruine et le retour des hordes visent la carte de CA : ni l'une ni l'autre ne sont démarrées ici.
local B = TLR_BASE;

B.famille{
	nom = "bst",
	cultures = {"wh_dlc03_bst_beastmen"},
	fichiers = {"main_warhammer/wh_dlc03_beastmen_moon", "wh2_dlc17_beastmen_tech", "wh2_dlc17_bloodgrounds", "wh2_dlc17_bst_ruination_progression"},
	donnees = function(carte)
		B.ajouter(Bloodgrounds.beastmen_factions, carte.hardes or {});
		B.ajouter(Ruination.beastmen_factions, carte.hardes or {});
	end,
	depart = {
		{"hardes presentes", function()
			Bloodgrounds.beastmen_factions = B.garder_presentes(Bloodgrounds.beastmen_factions);
			Ruination.beastmen_factions = B.garder_presentes(Ruination.beastmen_factions);
		end},
		{"Lune", "beastmen_moon:add_moon_phase_listeners"},
		{"technologies", "add_beast_tech_lock_listeners"},
		{"terres de sang", "Bloodgrounds:setup"},
		{"Ruine", "Ruination:add_ruination_listeners"},
	},
};
