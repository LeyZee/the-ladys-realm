-- tlr_montfort_03_victory.lua : les quatre objectifs, les travaux, la dernière armée, la fin. Écrit à blanc, rien vu en jeu.
-- Les trois premiers objectifs sont trois missions, chacune donne un point de croissance à Montfort. La mission de victoire reprend les quatre.
-- Niveau 4 : 8 000 or, 6 tours, 4 points de croissance (building_levels du kit 9.0.6) ; Montfort en gagne donc trois ici et un par lui-même.
local M = TLR_MONTFORT;

local VICTOIRE = "wh_main_short_victory";			-- mission de CA, même famille que celle de la Saison (wh_main_long_victory)
local TYPE_VICTOIRE = "wh_main_victory_type_short";	-- court, avec l'écran de fin (should_show_end_game_ui = 1)
local TOUR_ARMEE = 2;							-- deux tours après le clic, donc au troisième tour des travaux : le temps de gagner la porte
-- Champ de la Victoire impossible : (1104, 495) sur la grande carte. Faction de Kemmler ; si elle a été absorbée, une faction de bataille de CA
local ARMEE = {x = 143, y = 52, factions = {M.KEMMLER, "wh_main_vmp_vampire_counts_qb1"}, general = "wh_main_vmp_master_necromancer", niveau = 14, base = 14, attente = 6,
	-- quatorze unités, puis une de plus par saison passée à attendre une fois les travaux possibles : commencer tôt a donc un prix et un gain
	unites = {"wh_main_vmp_inf_grave_guard_0", "wh_main_vmp_inf_grave_guard_0", "wh_main_vmp_inf_grave_guard_0", "wh_main_vmp_inf_grave_guard_0",
		"wh_main_vmp_inf_skeleton_warriors_0", "wh_main_vmp_inf_skeleton_warriors_0", "wh_main_vmp_inf_skeleton_warriors_1", "wh_main_vmp_inf_skeleton_warriors_1",
		"wh_main_vmp_inf_crypt_ghouls", "wh_main_vmp_inf_crypt_ghouls", "wh_main_vmp_cav_black_knights_0", "wh_main_vmp_cav_black_knights_0",
		"wh_main_vmp_mon_dire_wolves", "wh_main_vmp_mon_varghulf",
		"wh_main_vmp_mon_vargheists", "wh_main_vmp_mon_dire_wolves", "wh_main_vmp_inf_grave_guard_0", "wh_main_vmp_cav_black_knights_0", "wh_main_vmp_inf_grave_guard_0"}};

-- les quatre villes tenues, aucune assiégée (le siège scripté de Viefin compte, même si le jeu n'y voit qu'une armée voisine)
local VILLES = {"montfort", "poussenc", "viefin", "vingtiennes"};
local function quatre_villes()
	for i = 1, #VILLES do
		if not M.a_moi(VILLES[i]) or M.region(VILLES[i]):garrison_residence():is_under_siege() then return false; end;
	end;
	return M.etat.viefin ~= "siege" and M.etat.viefin ~= "duc";
end;
-- 2 et 3 : la tanière n'est plus à son maître. Prise, rasée, ou prise par un autre : jamais un objectif impossible
local OBJECTIFS = {
	{rempli = quatre_villes},
	{rempli = function() return M.maitre("massif") ~= M.GROM; end, lieu = "massif"},
	{rempli = function() return M.maitre("blackstone_post") ~= M.KEMMLER; end, lieu = "blackstone_post"}
};

local function scripte(mission, cle)
	mission:add_new_objective("SCRIPTED");
	mission:add_condition("script_key " .. M.cle(cle));
	mission:add_condition("override_text mission_text_text_" .. M.cle(cle));
end;

local function creer_missions()
	for i = 1, 3 do
		local mm = mission_manager:new(M.joueur, M.cle("objective_" .. i));
		mm:set_mission_issuer("CLAN_ELDERS");
		scripte(mm, "objective_" .. i);
		mm:add_payload("text_display " .. M.cle("growth"));
		mm:trigger();
	end;
	local v = mission_manager:new(M.joueur, VICTOIRE);
	for i = 1, 4 do scripte(v, "objective_" .. i); end;
	v:add_payload("game_victory");
	v:set_victory_type(TYPE_VICTOIRE);
	v:set_victory_mission(true);
	v:set_show_mission(false);
	v:trigger();
end;

local function regarder_objectifs()
	local E = M.etat;
	for i = 1, 3 do
		if not E["objectif_" .. i] and OBJECTIFS[i].rempli() then
			E["objectif_" .. i] = M.tour();
			cm:complete_scripted_mission_objective(M.joueur, M.cle("objective_" .. i), M.cle("objective_" .. i), true);
			cm:complete_scripted_mission_objective(M.joueur, VICTOIRE, M.cle("objective_" .. i), true);
			-- le point attend dans la mémoire si Montfort est perdue ce jour-là
			E.points = (E.points or 0) + 1;
			M.message("objective_" .. i .. "_done");
			if OBJECTIFS[i].lieu then M.regarder(OBJECTIFS[i].lieu); end;
		end;
	end;
	if (E.points or 0) > 0 and M.a_moi("montfort") then
		cm:add_development_points_to_region(M.lieu("montfort"), E.points);
		E.points = 0;
	end;
end;

local function niveau() return M.niveau("montfort"); end;

-- la fin attend les deux : les travaux finis et l'armée battue, dans n'importe quel ordre, et les trois premiers objectifs
local function regarder_fin()
	local E = M.etat;
	if E.fini or E.armee ~= "battue" or niveau() < 4 or not M.a_moi("montfort") then return; end;
	if not E.objectif_4 then
		E.objectif_4 = M.tour();
		cm:complete_scripted_mission_objective(M.joueur, VICTOIRE, M.cle("objective_4"), true);
		M.message("objective_4_done");
		M.regarder("montfort");
	end;
	if E.objectif_1 and E.objectif_2 and E.objectif_3 then
		E.fini = true;
		-- une seule fin pour commencer ; les trois faits que les textes savent raconter sont déjà gardés :
		-- E.viefin ("tombee" ou non), E.ziflin ("sauve", "tombe", sinon tenu sans le duc), E.montfort_prise
		M.message("ending_screen");
		core:trigger_event("ScriptEventMontfortFin");
	end;
end;

local function chef_armee()
	local c = M.etat.armee_cqi and cm:get_character_by_cqi(M.etat.armee_cqi);
	if not c or c:is_null_interface() or not c:has_military_force() then return nil; end;
	return c;
end;

local function lancer_armee()
	local E = M.etat;
	if E.armee then return; end;
	local maitre;
	for i = 1, #ARMEE.factions do
		local f = M.faction(ARMEE.factions[i]);
		if f and not f:is_human() and not f:was_confederated() then maitre = ARMEE.factions[i]; break; end;
	end;
	if not maitre then M.dire("derniere armee : aucune faction"); return; end;
	local x, y = -1, -1;
	for _, distance in ipairs({2, 6, 12}) do
		if x < 0 then x, y = cm:find_valid_spawn_location_for_character_from_position(maitre, ARMEE.x, ARMEE.y, false, distance); end;
	end;
	if x < 0 then M.dire("derniere armee : aucune case libre, nouvel essai au prochain tour"); return; end;
	local attendu = E.annonce and E.clic and E.clic - E.annonce or 0;
	local combien = math.min(#ARMEE.unites, ARMEE.base + math.floor(attendu / ARMEE.attente));
	M.dire("derniere armee : " .. combien .. " unites, " .. attendu .. " tours attendus");
	local inv = invasion_manager:new_invasion(M.cle("last_host"), maitre, table.concat(ARMEE.unites, ",", 1, combien), {x, y});
	if not inv then return; end;
	inv:set_target("REGION", M.lieu("montfort"), M.joueur);
	inv:should_stop_at_end(false);
	inv:create_general(false, ARMEE.general, "", "", "", "");
	inv:add_character_experience(ARMEE.niveau, true);
	inv:apply_effect(M.SANS_ENTRETIEN, -1);
	inv:start_invasion(function(i)
		E.armee = "marche";
		E.armee_cqi = i:get_general():command_queue_index();
		E.armee_tour = M.tour();
		M.message("last_host");
		cm:make_region_visible_in_shroud(M.joueur, M.lieu("montfort"));
		core:trigger_event("ScriptEventMontfortDerniereArmee");
	end, true, false, false);
end;

M.inscrire({
	nom = "victoire",
	depart = creer_missions,

	charge = function()
		local E = M.etat;
		core:add_listener(M.cle("works_started"), "BuildingConstructionIssuedByPlayer", function(context)
			return context:building() == M.NIVEAU_4 and context:garrison_residence():region():name() == M.lieu("montfort");
		end, function()
			E.travaux, E.clic = M.tour(), M.tour();
			M.message("works_begun");
		end, true);
		-- l'événement d'annulation ne dit pas quel chantier : si les points de croissance sont revenus, c'était celui-là
		core:add_listener(M.cle("works_cancelled"), "BuildingCancelled", function(context)
			return E.travaux and context:garrison_residence():region():name() == M.lieu("montfort");
		end, function()
			cm:callback(function()
				if M.region("montfort"):has_development_points_to_upgrade() then E.travaux = false; M.dire("travaux annules"); end;
			end, 0.5);
		end, true);
		core:add_listener(M.cle("works_finished"), "BuildingCompleted", function(context)
			return context:building():name() == M.NIVEAU_4 and context:garrison_residence():region():name() == M.lieu("montfort");
		end, function()
			E.travaux = false;
			lancer_armee();		-- sans effet si elle est déjà venue
			cm:callback(function() M.essayer("fin", regarder_fin); end, 0.5);
		end, true);
		core:add_listener(M.cle("region_taken"), "RegionFactionChangeEvent", true, function(context)
			local perdue = context:region():name() == M.lieu("montfort");
			local vingtiennes = context:region():name() == M.lieu("vingtiennes");
			cm:callback(function()
				if perdue and not M.a_moi("montfort") then
					E.montfort_prise = true;
					if E.travaux then E.travaux = false; M.message("works_lost"); end;
				end;
				if vingtiennes and not E.vingtiennes and M.a_moi("vingtiennes") then
					E.vingtiennes = true;
					if not quatre_villes() then M.message("vingtiennes_back"); end;
				end;
				M.essayer("objectifs", regarder_objectifs);
				M.essayer("fin", regarder_fin);
			end, 0.5);
		end, true);
	end,

	tour = function(t)
		local E = M.etat;
		regarder_objectifs();
		if not E.annonce and not E.travaux and M.a_moi("montfort") and niveau() == 3 and M.region("montfort"):has_development_points_to_upgrade() then
			E.annonce = t;
			M.message("works_ready");
		end;
		if E.travaux and t >= E.travaux + TOUR_ARMEE then lancer_armee(); end;
		-- détruite par un autre, ou tombée en poussière sans bataille du joueur
		if E.armee == "marche" and not chef_armee() then E.armee = "battue"; end;
		regarder_fin();
	end,

	bataille = function(b)
		local E = M.etat;
		if E.armee == "marche" and b.chefs_perdants[E.armee_cqi] then
			-- battue une fois, elle tombe en poussière : pas de poursuite d'un reste d'armée après la grande bataille
			E.armee = "battue";
			local c = chef_armee();
			if c then cm:kill_character(M.ref(c), true, true); end;
		end;
		regarder_objectifs();
		regarder_fin();
	end
});
