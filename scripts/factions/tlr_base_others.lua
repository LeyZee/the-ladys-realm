-- tlr_base_others.lua : les factions seules de leur peuple. Un seul fichier, un module par peuple ; « others » les branche tous, chacun reste inerte
-- si son peuple n'est pas sur la carte. Pour n'en brancher qu'un, donner la liste dans carte.autres (par exemple {"ogr"}).
local B = TLR_BASE;

local PEUPLES = {
	-- Skavens (Pestilens, Fester) : les villes cachées du départ ne se posent que sur la carte de CA ; les nôtres demandent un script
	skv = {culture = "wh2_main_skv_skaven", fichiers = {"wh2_dlc12_under_empire"}, depart = {{"sous-empire", "add_under_empire_listeners"}}},
	-- Kairos
	tze = {culture = "wh3_main_tze_tzeentch", fichiers = {"wh3_campaign_daemon_cults", "wh3_campaign_greater_daemons", "wh3_campaign_great_game"},
		depart = {{"cultes demoniaques", function() B.une_fois("setup_daemon_cults"); end}, {"grands demons", function() B.une_fois("greater_daemons:setup_greater_daemons"); end}, {"Grand Jeu", "great_game_start"}}},
	-- Golgfag
	ogr = {culture = "wh3_main_ogr_ogre_kingdoms", fichiers = {"wh3_campaign_ogre_contracts", "wh3_dlc26_contracts", "wh3_dlc26_ogre_camps"},
		depart = {{"primes", "ogre_bounties:setup_ogre_contracts"}, {"camps", "ogre_camps:initialise"}, {"contrats", "merc_contracts:initialise", si = "wh3_dlc26_ogr_golgfag"}}},
	-- Cylostra : le tronc commun de CA n'est démarré qu'avec Harkon, qu'il lit sans vérifier ; et pas d'améliorations de navire (CA lit Harkon, Noctilus et Aranessa sans vérifier qu'ils existent : erreur au premier tour)
	cst = {culture = "wh2_dlc11_cst_vampire_coast", fichiers = {"wh2_dlc11_vampire_coast", "wh2_dlc11_roving_pirates", "wh2_dlc11_infamy", "wh2_dlc11_tech_tree", "wh2_dlc11_treasure_maps",
			"wh2_dlc11_vampire_coast_loyalty", "wh2_campaign_encounters_at_sea"},
		-- l'infamie classe dix équipages pirates des Empires, absents ici : la liste est vidée, ils ne sont jamais démarrés
		donnees = function() roving_pirates.pirate_details = {}; end,
		depart = {{"cote des vampires", "add_vampire_coast_listeners", si = "wh2_dlc11_cst_vampire_coast"}, {"infamie", "infamy:add_infamy_listeners"}, {"technologies", "add_vampire_coast_tech_tree_listeners"},
			{"tresors", "add_treasure_maps_listeners"}, {"rencontres en mer", function()
				local points = B.carte.mer or {};
				if #points == 0 then B.dire("aucun point en mer declare : pas de rencontre"); return; end;
				encounter_sea_location_set[cm:get_campaign_name()] = {points};
				setup_encounters_at_sea_listeners();
			end}}},
	-- Hauts Elfes (Aislinn joué par l'ordinateur, Tors) : les dilemmes seulement ; Aislinn et la domination citent nos lieux absents
	hef = {culture = "wh2_main_hef_high_elves", fichiers = {"wh3_dlc27_asur_dilemmas"}, depart = {{"dilemmes d'Asur", "asur_dilemmas:initialise"}}},
};

local ORDRE = {"skv", "tze", "ogr", "cst", "hef"};
local fichiers, depart, cultures, donnees = {}, {}, {}, {};
local voulus = B.carte and B.carte.autres or ORDRE;
for _, p in ipairs(voulus) do
	local q = PEUPLES[p];
	table.insert(cultures, q.culture);
	if q.donnees then table.insert(donnees, q.donnees); end;
	for _, f in ipairs(q.fichiers) do table.insert(fichiers, f); end;
	for _, e in ipairs(q.depart) do
		local appel = e[2];
		table.insert(depart, {p .. ", " .. e[1], function()
			if not B.culture_presente({q.culture}) then return; end;
			local f = is_function(appel) and appel or B.trouver(appel);
			if not f then error(tostring(appel) .. " introuvable"); end;
			f();
		end, si = e.si, appel = appel});
	end;
end;
B.famille{nom = "others", cultures = cultures, fichiers = fichiers, depart = depart,
	donnees = function(carte) for i = 1, #donnees do donnees[i](carte); end; end};
