-- tlr_montfort_05_houses.lua : deux Maisons, Childeric de Poussenc et Graeme de Petitmonte, étape 3. Écrit à blanc, rien vu en jeu.
-- Le duc appelle une bannière : des chevaliers rejoignent son armée pour huit tours, puis rentrent. Leur terre reste ouverte pendant ce temps.
--   Childeric : la garnison de Poussenc est épuisée tant que ses chevaliers sont loin.
--   Graeme    : pendant le siège des nains, des morts montent vers Petitmonte. Rendre les chevaliers, ou les garder et laisser brûler.
-- Loyauté de 0 à 10, comme « Vassals of the dukes » et la barre : hésitant (3 à 5) 2 unités, loyal (6 à 8) 3, juré (9 et 10) 4.
-- Dans cet essai elle ne descend jamais sous 3 : le défi (0 à 2) et la révolte viennent avec les six Maisons.
-- La valeur se lit sur la ville du seigneur : un lot sans effet par valeur, tlr_montfort_<maison>_loyalty_<3 à 10>.
-- Le jour de la dernière armée, chaque Maison loyale vient d'elle-même : c'est là que se paie ce que le duc a fait d'elles.
local M = TLR_MONTFORT;

local SERVICE, REPOS, UN_AN = 8, 8, 24;
local BAS, HAUT, JURE = 3, 10, 9;
local SANTE_GARNISON = 0.25;		-- part de vie laissée aux gardes de Poussenc
local MAISONS = {
	childeric = {ordre = 1, des = 3, loyaute = 6, garnison = "poussenc", fief = "poussenc",
		unites = {"wh_dlc07_brt_cav_knights_errant_0", "wh_main_brt_cav_mounted_yeomen_0", "wh_dlc07_brt_cav_knights_errant_0", "wh_dlc07_brt_cav_knights_errant_0"}},
	graeme = {ordre = 2, des = 7, loyaute = 7, fief = "montfort",
		unites = {"wh_main_brt_cav_knights_of_the_realm", "wh_dlc07_brt_inf_foot_squires_0", "wh_dlc07_brt_cav_knights_errant_0", "wh_main_brt_cav_mounted_yeomen_0"}}
};
local NOMS = {"childeric", "graeme"};

local function memoire(nom)
	local E = M.etat;
	E.maisons = E.maisons or {};
	if not E.maisons[nom] then E.maisons[nom] = {loyaute = MAISONS[nom].loyaute, unites = {}, chez_lui = 0}; end;
	return E.maisons[nom];
end;
local function humeur(h)
	if h.loyaute <= 5 then return "wavering", 2; elseif h.loyaute <= 8 then return "loyal", 3; end;
	return "sworn", 4;
end;
local function lot(nom, valeur) return M.cle(nom .. "_loyalty_" .. valeur); end;
-- un acte change la loyauté ; le message ne part que si l'humeur change, et jamais après un deuil, qui a déjà le sien
local function acte(nom, valeur, raison, deuil)
	local h = memoire(nom);
	local avant, humeur_avant = h.loyaute, humeur(h);
	h.loyaute = math.max(BAS, math.min(HAUT, avant + valeur));
	local apres = humeur(h);
	M.dire(nom .. " " .. valeur .. " (" .. raison .. ") : " .. h.loyaute .. " sur 10, " .. apres);
	if h.loyaute ~= avant then
		cm:remove_effect_bundle_from_region(lot(nom, avant), M.lieu(MAISONS[nom].fief));
		cm:apply_effect_bundle_to_region(lot(nom, h.loyaute), M.lieu(MAISONS[nom].fief), 0);
	end;
	if apres ~= humeur_avant and not deuil then M.message(nom .. "_" .. apres); end;
end;

-- unités de la bannière encore en vie, dans n'importe quelle armée du joueur
local function vivantes(h)
	local cherche, trouvees = {}, {};
	for i = 1, #h.unites do cherche[h.unites[i]] = true; end;
	local armees = M.faction(M.joueur):military_force_list();
	for i = 0, armees:num_items() - 1 do
		local liste = armees:item_at(i):unit_list();
		for j = 0, liste:num_items() - 1 do
			local n = liste:item_at(j):command_queue_index();
			if cherche[n] then table.insert(trouvees, n); end;
		end;
	end;
	return trouvees;
end;
local function en_service(h) return #h.unites > 0; end;

local function ouvrir_garnison(nom)
	local ville = MAISONS[nom].garnison;
	if not ville or not M.a_moi(ville) then return; end;
	local g = cm:get_armed_citizenry_from_garrison(M.region(ville):garrison_residence());
	if not g or g:is_null_interface() then return; end;
	local liste = g:unit_list();
	for i = 0, liste:num_items() - 1 do
		local u = liste:item_at(i);
		if u:unit_class() ~= "com" and u:percentage_proportion_of_full_strength() > SANTE_GARNISON * 100 then
			cm:set_unit_hp_to_unary_of_maximum(u, SANTE_GARNISON);
		end;
	end;
end;

local function appeler_banniere(nom, gratuite)
	local h, duc = memoire(nom), M.chef(M.joueur);
	if not duc or en_service(h) then return false; end;
	local _, combien = humeur(h);
	if h.repose then combien, h.repose = math.min(4, combien + 1), false; end;
	local liste = {};
	for i = 1, combien do liste[i] = MAISONS[nom].unites[i]; end;
	h.unites = M.ajouter(duc, liste);
	if #h.unites == 0 then return false; end;
	h.fin, h.gratuite = M.tour() + SERVICE, gratuite or false;
	if not gratuite then ouvrir_garnison(nom); end;
	return true;
end;

local function rentrer(nom)
	local h = memoire(nom);
	if not en_service(h) then return; end;
	local reste = vivantes(h);
	for i = 1, #reste do cm:remove_unit_by_cqi(reste[i]); end;
	h.unites, h.chez_lui = {}, M.tour() + REPOS;
	if #reste == 0 then
		M.message(nom .. "_lost");
		acte(nom, -1, "aucun n'est rentre", true);
	end;
end;

-- Petitmonte : la fumée monte deux tours avant le feu
local function menace_petitmonte()
	return M.etat.ziflin == "siege" or M.etat.ziflin == "duc";
end;
local FUMEE = {
	{"petitmonte_send_home", function()
		rentrer("graeme");
		M.etat.petitmonte = "sauve";
		acte("graeme", 1, "Petitmonte defendu");
	end},
	{"petitmonte_keep", function() M.etat.petitmonte = "condamne"; M.etat.petitmonte_tour = M.tour() + 1; end}
};

local function choix_appel(nom)
	return {
		{nom .. "_call", function()
			memoire(nom).demande = true;
			if appeler_banniere(nom) and nom == "graeme" and menace_petitmonte() and not M.etat.petitmonte then M.etat.petitmonte = "fumee"; M.etat.petitmonte_tour = M.tour() + 1; end;
		end},
		{nom .. "_leave", function() local h = memoire(nom); h.chez_lui, h.repose, h.demande = M.tour() + SERVICE, true, true; end}
	};
end;
-- une Maison ne redemande que s'il y a de quoi se battre : un ennemi chez nous, la dernière armée, ou le duc en terre ennemie
local TERRES = {"montfort", "poussenc", "viefin", "vingtiennes"};
local function de_quoi_se_battre(duc)
	if M.etat.armee == "marche" then return true; end;
	for i = 1, #TERRES do if M.a_moi(TERRES[i]) and M.ennemi_dans(TERRES[i]) then return true; end; end;
	if not duc:has_region() or duc:region():is_abandoned() then return false; end;
	return duc:region():owning_faction():at_war_with(M.faction(M.joueur));
end;
M.inscrire({
	nom = "maisons",

	depart = function()
		for i = 1, #NOMS do cm:apply_effect_bundle_to_region(lot(NOMS[i], memoire(NOMS[i]).loyaute), M.lieu(MAISONS[NOMS[i]].fief), 0); end;
	end,

	charge = function()
		for i = 1, #NOMS do
			local nom = NOMS[i];
			memoire(nom);
			M.reponse(nom .. "_banner", choix_appel(nom));
		end;
		M.reponse("petitmonte_smoke", FUMEE);
		core:add_listener(M.cle("houses_ziflin"), "ScriptEventMontfortZiflin", true, function()
			-- son grand souhait : sauver les nains le rend juré d'un coup, sauf si Petitmonte a brûlé pour cela
			if M.etat.ziflin ~= "sauve" then acte("graeme", -1, "les nains perdus");
			elseif M.etat.petitmonte == "brule" then acte("graeme", 1, "les nains sauves, Petitmonte brule");
			else acte("graeme", math.max(1, JURE - memoire("graeme").loyaute), "les nains sauves"); end;
		end, true);
		core:add_listener(M.cle("houses_last_host"), "ScriptEventMontfortDerniereArmee", true, function()
			for i = 1, #NOMS do
				local h = memoire(NOMS[i]);
				if humeur(h) ~= "wavering" and appeler_banniere(NOMS[i], true) then M.message(NOMS[i] .. "_rides"); end;
			end;
		end, true);
	end,

	tour = function(t)
		local E = M.etat;
		-- le feu de Petitmonte passe avant tout le reste
		if E.petitmonte == "condamne" and t >= E.petitmonte_tour then
			E.petitmonte = "brule";
			cm:apply_effect_bundle_to_region(M.cle("petitmonte_burned"), M.lieu("montfort"), 10);
			M.message("petitmonte_burned");
			acte("graeme", -2, "Petitmonte brule");
		elseif E.petitmonte == "fumee" and t >= E.petitmonte_tour then
			-- pas de choix si les chevaliers sont morts ou rentrent ce tour-ci
			local h = memoire("graeme");
			if not menace_petitmonte() or not en_service(h) or #vivantes(h) == 0 or t >= h.fin then E.petitmonte = false;
			else M.proposer("petitmonte_smoke", 10, true, FUMEE); end;
		end;
		for i = 1, #NOMS do
			local nom = NOMS[i];
			local h, R = memoire(nom), MAISONS[nom];
			if en_service(h) then
				if #vivantes(h) == 0 or t >= h.fin then rentrer(nom);
				elseif not h.gratuite then ouvrir_garnison(nom); end;
			else
				local duc = M.chef(M.joueur);
				local pressee = nom == "graeme" and menace_petitmonte();
				if t >= R.des and t >= h.chez_lui and duc and M.nombre(duc) < M.PLACES and M.a_moi(R.fief) and (pressee or not h.demande or de_quoi_se_battre(duc)) then
					M.proposer(nom .. "_banner", pressee and 8 or 4 - R.ordre, pressee, choix_appel(nom));
				end;
			end;
		end;
	end,

	bataille = function(b)
		if not b.gagnants[M.joueur] then return; end;
		local duc = M.chef(M.joueur);
		if not duc or not b.chefs_gagnants[duc:command_queue_index()] then return; end;
		for i = 1, #NOMS do
			local h = memoire(NOMS[i]);
			if en_service(h) and (not h.gloire or M.tour() >= h.gloire + UN_AN) and #vivantes(h) > 0 then h.gloire = M.tour(); acte(NOMS[i], 1, "une victoire ensemble"); end;
		end;
	end
});
