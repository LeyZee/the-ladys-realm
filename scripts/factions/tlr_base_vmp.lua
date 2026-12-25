-- tlr_base_vmp.lua : Morts-vivants (Kemmler, Duc Écarlate, morts de Mercal), refonte 9.0.
-- ATTENTION : tlr_montfort_06_dead.lua charge aussi les cadavres. Avec ce module, retirer ce chargement, sinon Kemmler reçoit le double (G2).
local B = TLR_BASE;

B.famille{
	nom = "vmp",
	cultures = {"wh_main_vmp_vampire_counts"},
	fichiers = {
		-- pas de victory_objectives_config : il donnerait au joueur les missions de victoire des Empires, sur des régions absentes
		"main_warhammer/wh3_dlc29_nag_mortarchs",
		"wh3_dlc29_vampire_lairs", "wh3_dlc29_vampire_covens", "wh3_dlc29_vampire_bloodlines", "wh3_dlc29_vampire_technology",
		"wh3_dlc29_vampire_corpses", "wh3_dlc29_vampire_corpses_distribution",
	},
	donnees = function(carte)
		-- repaires : les nôtres, ou aucun. Ceux des Empires citent des régions absentes (P3)
		local d = vampire_lairs.lair_spawning_data;
		d.factions = carte.repaires or {};
		d.ignore_provinces_and_regions = {};
		-- deux technologies donnent un repaire tiré au hasard : CA ne prévoit ni la faction des repaires absente, ni un tirage vide
		local tirer, donner = vampire_lairs.discover_random_lair, vampire_lairs.occupy_lair;
		vampire_lairs.discover_random_lair = function(self, ...)
			if not B.presente(self.lair_faction) then return nil; end;
			return tirer(self, ...);
		end;
		vampire_lairs.occupy_lair = function(self, repaire, ...)
			if not repaire then B.dire("vmp : aucun repaire a donner"); return; end;
			return donner(self, repaire, ...);
		end;
		-- repaires à éveiller pour ouvrir une technologie : {clé = nombre} ; sinon les nombres de CA (1, 2, 3)
		for _, q in ipairs(vampire_technology.locked_techs_vampires.techs or {}) do
			q.lairs = (carte.repaires_requis or {})[q.key] or q.lairs;
		end;
		-- technologies : seuils en cadavres à l'échelle de la carte, et listes réduites à nos factions
		local t = vampire_technology;
		for _, q in ipairs(t.locked_techs_necromancers.techs or {}) do
			if is_number(q.corpses) then q.corpses = math.floor(q.corpses * (carte.part_des_cadavres or 1)); end;
		end;
		t.locked_techs_vampires.factions = carte.necromanciens or {};		-- un nécromancien gagne les techniques des vampires, et l'inverse
		t.locked_techs_necromancers.factions = carte.vampires or {};
		t.starting_vampire_techs, t.starting_necromancer_techs = {}, {};
		for _, f in ipairs(carte.necromanciens or {}) do
			table.insert(t.starting_vampire_techs, {faction = f, tech = "wh3_main_tech_vmp_vampires_main_1"});
			table.insert(t.starting_necromancer_techs, {faction = f, tech = "wh3_main_tech_vmp_necromancers_0"});
			table.insert(t.starting_necromancer_techs, {faction = f, tech = "wh3_main_tech_vmp_necromancers_1"});
		end;
		for _, f in ipairs(carte.vampires or {}) do
			table.insert(t.starting_vampire_techs, {faction = f, tech = "wh3_main_tech_vmp_vampires_main_1"});
			table.insert(t.starting_vampire_techs, {faction = f, tech = "wh3_main_tech_vmp_vampires_main_2"});
			table.insert(t.starting_necromancer_techs, {faction = f, tech = "wh3_main_tech_vmp_necromancers_0"});
		end;
	end,
	depart = {
		-- sans repaire à nous, le module de CA n'est pas démarré
		{"repaires", function() if #(B.carte.repaires or {}) > 0 then vampire_lairs:initialise(); end; end},
		-- lignées : missions de confédération gardées seulement pour les factions présentes, et leurs écouteurs retirés, sinon Neferata et le
		-- Ghorst lisent une mission absente à chaque début de tour (P6). Leurs noms commencent tous par VampireBloodlines<seigneur>
		{"lignees", function()
			local gardees, partis = {}, {};
			for cle, m in pairs(vampire_bloodlines.confederation_missions) do
				if B.presente(m.target_faction) then gardees[cle] = m; else table.insert(partis, (string.match(cle, "confederate_lord_(%a+)"))); end;
			end;
			vampire_bloodlines.confederation_missions = gardees;
			vampire_bloodlines:initialise();
			local noms = {};
			for _, liste in pairs(core.event_listeners) do
				for i = 1, #liste do
					for _, p in ipairs(partis) do
						local debut = "vampirebloodlines" .. p;
						if string.sub(string.lower(tostring(liste[i].name)), 1, #debut) == debut then table.insert(noms, liste[i].name); end;
					end;
				end;
			end;
			for i = 1, #noms do core:remove_listener(noms[i]); end;
		end},
		{"cadavres", "vampire_corpses:initialise"},
		{"technologies", "vampire_technology:initialise"},
		{"cadavres des batailles", "vampire_corpses_distribution:initialise"},
	},
};
