-- tlr_base_grn.lua : Peaux-vertes (7 factions). Waaagh et ferraille pour tous, chaudron pour Grom seul.
local B = TLR_BASE;

B.famille{
	nom = "grn",
	cultures = {"wh_main_grn_greenskins"},
	-- L'histoire de Grom (wh2_dlc15_grom_story) vise Tor Yvresse, absente : ni chargée, ni démarrée
	fichiers = {"wh2_dlc15_waaagh", "wh2_dlc15_salvage", "wh2_dlc15_grom_cauldron"},
	donnees = function(carte)
		-- CA ne donne la Waaagh qu'à six clés, sans message pour les autres. Une tribu ajoutée reçoit les textes de Grimgor, les plus généraux
		for _, f in ipairs(carte.waaagh or {}) do
			waaagh.faction_data[f] = waaagh.faction_data[f] or {
				event_title = waaagh.faction_data.wh_main_grn_greenskins.event_title,
				event_description = waaagh.faction_data.wh_main_grn_greenskins.event_description,
			};
		end;
	end,
	depart = {
		{"ferraille", "salvage:initialise"},
		{"Waaagh", "waaagh:add_waaagh_listeners"},
		{"chaudron", "add_grom_food_listeners", si = "wh2_dlc15_grn_broken_axe"},
	},
};
