-- tlr_montfort_04_gate.lua : la Grande Porte, étape 3. Écrit à blanc, rien vu en jeu. La jauge, c'est la route : un nombre de convois, de 1 à 6 (8
-- quand les grands travaux sont finis), lisible sur Montfort et, plus tard, en vraies charrettes sur la carte.
--   ouverte : un convoi de plus tous les deux tours, croissance, meilleures relations avec l'Empire et les nains ; aucun or
--   péage   : 50 or par convoi et par tour, un convoi de moins tous les deux tours ; réglage du départ
--   guerre  : rien ne bouge et rien ne brûle, l'ennemi marche 15 % moins loin, nos troupes s'y défendent mieux ; ni or ni croissance
-- Un ennemi dans la région brûle deux convois par tour, dès son second tour, si la porte n'est pas sur pied de guerre.
-- Fermer sera permis à tout moment avec le panneau (sans lui, le capitaine le propose dès que l'ennemi paraît) et dure trois tours au moins ; les autres ordres tiennent une saison (six tours).
-- Même famille que le compas de Cathay (CA) : ce qu'on choisit grandit, le reste s'use, et l'on ne change pas quand on veut.
-- Une fenêtre ne s'ouvre que si la situation a changé : premier ordre, ennemi, route pleine, route vide, passage libre.
local M = TLR_MONTFORT;

local OR_CONVOI, DEBUT, PLEINE, PLEINE_4, VIDE = 50, 3, 6, 8, 2;
local RYTHME, BRULES = 2, 2;
local PREMIER_TOUR, SAISON, FERMEE, SILENCE = 6, 6, 3, 12;
local RELATIONS = 12;		-- un même ordre ne touche aux relations qu'une fois tous les douze tours : fermer puis rouvrir ne les fait pas monter
local REGLAGES = {"open", "toll", "war"};

local function pleine() return M.niveau("montfort") >= 4 and PLEINE_4 or PLEINE; end;
local function age(t) return t - (M.etat.porte_tour or 0); end;

local function poser_effet()
	local region = M.lieu("montfort");
	for i = 1, #REGLAGES do cm:remove_effect_bundle_from_region(M.cle("gate_" .. REGLAGES[i]), region); end;
	if M.a_moi("montfort") then cm:apply_effect_bundle_to_region(M.cle("gate_" .. M.etat.porte), region, 0); end;
end;
local function poser_route(n)
	local E, region = M.etat, M.lieu("montfort");
	if E.route then cm:remove_effect_bundle_from_region(M.cle("road_" .. E.route), region); end;
	E.route = math.max(1, math.min(pleine(), n));
	cm:apply_effect_bundle_to_region(M.cle("road_" .. E.route), region, 0);
end;
-- pour les charrettes de la carte et le panneau : tout se lit dans TLR_MONTFORT.etat (porte, route, route_brulee)
local function annoncer() core:trigger_event("ScriptEventMontfortPorte"); end;

local function regler(choisi)
	return function()
		local E = M.etat;
		E.porte = choisi;
		poser_effet();
		local dernier = E["porte_relations_" .. choisi];
		local compte = not dernier or M.tour() - dernier >= RELATIONS;
		if compte then E["porte_relations_" .. choisi] = M.tour(); end;
		if not compte then
			M.dire("porte : relations deja comptees pour " .. choisi);
		elseif choisi == "open" then
			cm:apply_dilemma_diplomatic_bonus(M.joueur, M.EMPIRE, 3);
			local nains = M.faction(M.NAINS);
			if nains and not nains:is_dead() then cm:apply_dilemma_diplomatic_bonus(M.joueur, M.NAINS, 3); end;
		elseif choisi == "war" then
			cm:apply_dilemma_diplomatic_bonus(M.joueur, M.EMPIRE, -2);
		end;
		annoncer();
	end;
end;
-- redire l'ordre en place au premier choix ne rejoue pas ses relations
local function choisir(choisi)
	return function()
		if choisi ~= M.etat.porte then regler(choisi)(); end;
		M.etat.porte_tour, M.etat.porte_silence = M.tour(), 0;
	end;
end;
-- « laisse comme ça » : le capitaine ne revient pas avec la même question avant deux saisons ; un ennemi, lui, est toujours annoncé
local function attendre() M.etat.porte_silence = M.tour() + SILENCE; end;
local OUVRIR, PEAGE, GUERRE = {"gate_open", choisir("open")}, {"gate_toll", choisir("toll")}, {"gate_war", choisir("war")};
local LAISSER = {"gate_stay", attendre};
local PREMIER = {OUVRIR, PEAGE, GUERRE};
local DANGER, RICHE, MAIGRE, LIBRE = {GUERRE, {"gate_hold", function() end}}, {PEAGE, LAISSER}, {OUVRIR, LAISSER}, {OUVRIR, PEAGE, LAISSER};

-- une armée en guerre avec nous dans la région, ou la dernière armée en marche
local function danger() return M.etat.armee == "marche" or M.ennemi_dans("montfort"); end;

M.inscrire({
	nom = "porte",
	depart = function() poser_route(DEBUT); regler("toll")(); end,	-- la route avant l'annonce : qui écoute doit tout trouver rempli
	charge = function()
		M.reponse("great_gate", PREMIER);
		M.reponse("gate_danger", DANGER);
		M.reponse("gate_full", RICHE);
		M.reponse("gate_thin", MAIGRE);
		M.reponse("gate_clear", LIBRE);
	end,
	tour = function(t)
		local E = M.etat;
		if not M.a_moi("montfort") then
			if not E.porte_perdue then E.porte_perdue = true; poser_effet(); end;	-- l'occupant ne garde pas nos effets
			return;
		end;
		if E.porte_perdue then E.porte_perdue = false; poser_effet(); poser_route(1); annoncer(); end;	-- reprise : le réglage du joueur, une route vide

		local ennemi = danger();
		if not ennemi then E.porte_alerte = false; end;
		if ennemi and E.porte_alerte and E.porte ~= "war" and E.route > 1 then
			poser_route(E.route - BRULES);
			E.route_brulee = t;
			if E.porte_alerte ~= "brule" then E.porte_alerte = "brule"; M.message("carts_burned"); end;
			annoncer();
		elseif not ennemi and E.porte_tour and age(t) > 0 and age(t) % RYTHME == 0 then
			local avant = E.route;
			if E.porte == "open" then poser_route(avant + 1); elseif E.porte == "toll" then poser_route(avant - 1); end;
			if E.route ~= avant then annoncer(); end;
		end;
		if E.porte == "toll" then cm:treasury_mod(M.joueur, OR_CONVOI * E.route); end;

		if ennemi then
			if not E.porte_alerte then
				E.porte_alerte = "vu";
				if E.porte ~= "war" then M.proposer("gate_danger", 9, true, DANGER); end;
			end;
		elseif not E.porte_tour then
			if t >= PREMIER_TOUR then M.proposer("great_gate", 2, false, PREMIER); end;
		elseif t < (E.porte_silence or 0) then return;
		elseif E.porte == "war" then
			if age(t) >= FERMEE then M.proposer("gate_clear", 2, false, LIBRE); end;
		elseif age(t) >= SAISON then
			if E.porte == "open" and E.route >= pleine() then M.proposer("gate_full", 2, false, RICHE);
			elseif E.porte == "toll" and E.route <= VIDE then M.proposer("gate_thin", 2, false, MAIGRE); end;
		end;
	end
});
