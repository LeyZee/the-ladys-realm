-- tlr_base_brt.lua : Bretonniens (19 factions de la grande carte). Remplace le bloc [PILOT] de scripting.lua : ne jamais garder les deux.
local B = TLR_BASE;

B.famille{
	nom = "brt",
	cultures = {"wh_main_brt_bretonnia"},
	fichiers = {
		"main_warhammer/wh_dlc07_bretonnia", "main_warhammer/wh_dlc07_blessing_of_the_lady", "main_warhammer/wh_dlc07_diplomatic_tech",
		"main_warhammer/wh_dlc07_peasant_economy", "wh_campaign_bretonnia_chivalry", "main_warhammer/wh_dlc07_virtues_and_traits",
		"main_warhammer/wh_dlc07_the_green_knight", "main_warhammer/wh_dlc07_vows", "wh2_dlc14_repanse_confederation",
	},
	-- Un duché absent de la carte : sa technologie d'héraldique se recherche sans effet, sans erreur (CA vérifie la faction). Six duchés n'ont
	-- pas de technologie d'héraldique : la leur demande un dilemme et une technologie neufs.
	neuve = {
		{"voeux de depart", "add_starting_vows"},
	},
	depart = {
		{"pas de guerre d'errance", function()
			for _, f in ipairs(B.carte.sans_errance or {}) do cm:set_saved_value("bretonnia_final_battle_issued_" .. f, true); end;
		end},
		{"Bretonnie", "Add_Bretonnia_Listeners"},
		{"benediction de la Dame", "Add_Lady_Blessing_Listeners"},
		{"heraldique", "Add_Bretonnia_Technology_Listeners"},
		{"paysans", "Add_Peasant_Economy_Listeners"},
		{"vertus", "Add_Virtues_and_Traits_Listeners"},
		{"chevalerie", "Add_Chivalry_Listeners"},
		{"Chevalier vert", "add_green_knight_listeners"},
		{"paysans du premier tour", function()
			local l = cm:get_human_factions();
			for i = 1, #l do
				local f = cm:get_faction(l[i]);
				if f:culture() == "wh_main_brt_bretonnia" then Calculate_Economy_Penalty(f); end;
			end;
		end},
		{"confederation de Repanse", "add_repanse_confederation_listeners", si = "wh2_dlc14_brt_chevaliers_de_lyonesse"},
	},
};
