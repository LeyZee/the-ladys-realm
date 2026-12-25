-- tlr_base_nor.lua : Norses (Wulfrik, Skaelings, puis Bjornlings et Sarls).
-- Pas de chasse aux monstres (352 régions des Empires). 22 technologies sont verrouillées par le module common : elles s'ouvrent par dix
-- victoires contre un peuple, ou par une ville. Celles des peuples absents de notre carte resteraient fermées pour toujours : on les ouvre au départ.
local B = TLR_BASE;

B.famille{
	nom = "nor",
	cultures = {"wh_dlc08_nor_norsca"},
	fichiers = {
		"main_warhammer/wh_dlc08_norsca", "main_warhammer/wh_dlc08_norscan_gods", "wh3_dlc27_nor_kinfolk", "wh3_dlc27_nor_pillaging",
		"wh3_dlc27_nor_treacheries", "main_warhammer/wh3_dlc27_nor_generic",
	},
	donnees = function(carte)
		B.ajouter(nor_pillaging.pillage_enabled_factions, carte.pillards or {});
	end,
	-- après le module common, qui les verrouille : d'où l'étape au départ et non en partie neuve
	depart = {
		{"Norses", "Add_Norsca_Listeners"},
		{"dieux", "norscan_gods:initialise"},
		{"parente", "norsca_kinfolk:initialise"},
		{"pillage", "nor_pillaging:initialise"},
		{"traitrises", "nor_treacheries:initialise"},
		{"commun aux Norses", "nor_generic:initialise"},
		{"technologies sans ennemi possible", function()
			if not cm:is_new_game() or not scripted_technology_tree then return; end;
			local l = cm:get_faction_list();
			for tech, d in pairs(scripted_technology_tree.norsca_techs_battle_wins) do
				if not (B.carte.lieux_norses or {})[tech] and not B.culture_presente({d.target_culture}) then
					for i = 0, l:num_items() - 1 do
						local f = l:item_at(i);
						if f:culture() == "wh_dlc08_nor_norsca" then cm:unlock_technology(f:name(), tech); end;
					end;
				end;
			end;
		end},
	},
};
