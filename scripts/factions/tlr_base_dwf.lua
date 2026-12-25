-- tlr_base_dwf.lua : Nains (Montagnes Grises, Voûtes). Rancunes, Profondeurs, forge.
-- Les trois groupes de régions dwarf_historical_*_<campagne> viennent de nos tables : sans eux, erreur au premier tour (I4).
-- Les rancunes légendaires (wh3_campaign_grudges_legendary) ne sont pas chargées : elles citent 21 régions des Empires et n'ont rien pour nous.
local B = TLR_BASE;

B.famille{
	nom = "dwf",
	cultures = {"wh_main_dwf_dwarfs"},
	fichiers = {"wh3_campaign_grudges", "wh3_campaign_grudges_starting_missions", "wh3_dlc25_grudge_cycles", "wh3_campaign_forge", "wh3_campaign_underdeep"},
	donnees = function(carte)
		local c = cm:get_campaign_name();
		grudge_cycle.starting_grudges[c] = carte.rancunes or {};
		starting_grudge_missions.faction_missions[c] = starting_grudge_missions.faction_missions[c] or {};
		book_of_grudges.dwarf_culture_regions[c] = carte.villes_naines or {};
		grudge_cycle.minimum_world_grudges = carte.rancunes_seuil or grudge_cycle.minimum_world_grudges;
		grudge_cycle.target_grudge_base = carte.rancunes_objectif or grudge_cycle.target_grudge_base;
	end,
	depart = {
		-- CA lit le nom de la ville avant de vérifier qu'elle existe
		{"villes naines", function()
			local l = {};
			for _, cle in ipairs(B.carte.villes_naines or {}) do
				local r = cm:get_region(cle);
				if r and not r:is_null_interface() then table.insert(l, cle); else B.faute("dwf, villes naines", "region inconnue : " .. cle); end;
			end;
			book_of_grudges.dwarf_culture_regions[cm:get_campaign_name()] = l;
		end},
		-- une cible absente ferait une rancune contre personne
		{"cycles de rancunes", function()
			local r = grudge_cycle.starting_grudges[cm:get_campaign_name()];
			for cle in pairs(B.carte.rancunes or {}) do
				if not B.presente(cle) then r[cle] = nil; end;
			end;
			grudge_cycle:initialise();
		end},
		{"rancunes de depart", "starting_grudge_missions:initialise"},
		{"forge", "ancillary_item_forge:initialise"},
		{"Profondeurs", "add_underdeep_listeners"},
	},
};
