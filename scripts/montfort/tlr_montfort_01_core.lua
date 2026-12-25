-- tlr_montfort_01_core.lua : réglages, mémoire et outils communs des scripts de Montfort. jamais vu en jeu.
-- Six fichiers, chargés dans l'ordre de leur nom : 1 socle, 2 ouverture, 3 victoire, 4 porte, 5 maisons, 6 morts. Les fichiers 4 et 5 et le 6 peuvent être retirés du pack sans rien casser. Tout est inerte si le joueur n'est pas Montfort ou si la carte est une autre.
TLR_MONTFORT = {};
local M = TLR_MONTFORT;

M.PREFIXE = "tlr_montfort_";					-- tout ce qui est à nous
M.LIEUX = "saison_montfort_";					-- les régions de la carte d'essai, qui gardent leur nom
M.CAMPAGNE = "saison_montfort_pilot";
M.JOUEURS = {"wh_main_brt_bretonnia", "mixer_brt_montfort"};	-- Louen tient la place de Folcard sur la carte d'essai
M.GROM = "wh2_dlc15_grn_broken_axe";
M.KEMMLER = "wh2_dlc11_vmp_the_barrow_legion";
M.NAINS = "wh_main_dwf_karak_ziflin";
M.EMPIRE = "wh_main_emp_empire";
M.NIVEAU_4 = "wh_main_brt_settlement_major_4";
M.SANS_ENTRETIEN = "wh_main_bundle_military_upkeep_free_force";
-- cases écrites dans ces scripts : celles du pilote, rangée 0 au sud, comme startx et starty
M.PLACES = 20;							-- unités d'une armée, seigneur compris

function M.cle(nom) return M.PREFIXE .. nom; end;
function M.lieu(nom) return M.LIEUX .. nom; end;

-- mémoire de la partie : une seule table, écrite dans la sauvegarde
M.etat = {};
cm:add_saving_game_callback(function(context) cm:save_named_value(M.cle("state"), M.etat, context); end);
cm:add_loading_game_callback(function(context) M.etat = cm:load_named_value(M.cle("state"), {}, context); end);

function M.dire(t) out("[MONTFORT] " .. tostring(t)); end;

-- une erreur dans une règle ne doit pas arrêter les autres
function M.essayer(nom, f, ...)
	local a = {...};
	local ok, r = pcall(function() return f(unpack(a)); end);
	if not ok then
		script_error("[MONTFORT] " .. nom .. " : " .. tostring(r));
		return nil;
	end;
	return r;
end;

function M.tour() return cm:model():turn_number(); end;
function M.faction(cle)
	local f = cm:get_faction(cle);
	if f and not f:is_null_interface() then return f; end;
	return nil;
end;
function M.region(nom)
	local r = cm:get_region(M.lieu(nom));
	if r and not r:is_null_interface() then return r; end;
	return nil;
end;
-- clé de la faction maîtresse, "" pour une ruine
function M.maitre(nom)
	local r = M.region(nom);
	if not r or r:is_abandoned() or r:owning_faction():is_null_interface() then return ""; end;
	return r:owning_faction():name();
end;
-- la guerre, sauf si le départ l'a déjà ouverte
function M.guerre(cle, cible)
	local a, b = M.faction(cle), M.faction(cible);
	if a and b and not a:at_war_with(b) then cm:force_declare_war(cle, cible, false, false, true); end;
end;
function M.a_moi(nom) return M.maitre(nom) == M.joueur; end;

-- le chef d'une faction s'il commande une armée en campagne, sinon nil
function M.chef(cle)
	local f = M.faction(cle);
	if not f or f:is_dead() or not f:has_faction_leader() then return nil; end;
	local c = f:faction_leader();
	if c:is_null_interface() or c:is_wounded() or not c:has_military_force() then return nil; end;
	return c;
end;
function M.ref(personnage) return "character_cqi:" .. personnage:command_queue_index(); end;
function M.nombre(personnage) return personnage:military_force():unit_list():num_items(); end;
function M.dans(personnage, nom)
	return personnage:has_region() and personnage:region():name() == M.lieu(nom);
end;
-- niveau du bâtiment principal, 0 pour une ruine
function M.niveau(nom)
	local r = M.region(nom);
	if not r or r:is_abandoned() then return 0; end;
	return r:settlement():primary_slot():building():building_level();
end;
-- une armée en guerre avec le joueur est-elle dans cette région ?
function M.ennemi_dans(nom)
	local ennemis = M.faction(M.joueur):factions_at_war_with();
	for i = 0, ennemis:num_items() - 1 do
		local armees = ennemis:item_at(i):military_force_list();
		for j = 0, armees:num_items() - 1 do
			local a = armees:item_at(j);
			if a:has_general() and not a:is_armed_citizenry() and M.dans(a:general_character(), nom) then return true; end;
		end;
	end;
	return false;
end;
function M.pres(a, b, hexes)
	local dx, dy = a:logical_position_x() - b:logical_position_x(), a:logical_position_y() - b:logical_position_y();
	return dx * dx + dy * dy <= hexes * hexes;
end;

-- tenir sur place le chef d'une faction, ou le lui rendre. L'ordre est gardé en mémoire et redonné à chaque tour et à chaque chargement :
-- un chef blessé le jour où on le libère est donc libéré à son retour
local function appliquer_tenue(cle)
	local c = M.chef(cle);
	if not c then return; end;
	if M.etat.tenus[cle] then
		cm:cai_disable_movement_for_character(M.ref(c));
	else
		cm:cai_enable_movement_for_character(M.ref(c));
		M.etat.tenus[cle] = nil;
	end;
end;
function M.tenir(cle, oui)
	M.etat.tenus = M.etat.tenus or {};
	M.etat.tenus[cle] = oui;
	appliquer_tenue(cle);
end;
local function redonner_les_ordres()
	local cles = {};
	for cle in pairs(M.etat.tenus or {}) do table.insert(cles, cle); end;
	for i = 1, #cles do appliquer_tenue(cles[i]); end;
end;

-- ajoute des unités à une armée, dans la limite des places ; rend la liste des numéros des unités arrivées
function M.ajouter(personnage, unites)
	local arrivees = {};
	for i = 1, #unites do
		local liste = personnage:military_force():unit_list();
		if liste:num_items() >= M.PLACES then break; end;
		local avant = {};
		for j = 0, liste:num_items() - 1 do avant[liste:item_at(j):command_queue_index()] = true; end;
		cm:grant_unit_to_character(M.ref(personnage), unites[i]);
		liste = personnage:military_force():unit_list();
		for j = 0, liste:num_items() - 1 do
			local n = liste:item_at(j):command_queue_index();
			if not avant[n] then table.insert(arrivees, n); end;
		end;
	end;
	return arrivees;
end;

-- retire d'une liste d'unités ce qui dépasse un nombre donné ; le chef et les héros restent
function M.reduire(liste, garde)
	local partent = {};
	for i = liste:num_items() - 1, 0, -1 do
		local u = liste:item_at(i);
		if liste:num_items() - #partent > garde and u:unit_class() ~= "com" then table.insert(partent, u:command_queue_index()); end;
	end;
	for i = 1, #partent do cm:remove_unit_by_cqi(partent[i]); end;
end;

-- messages à un bouton : la clé de l'incident est l'identifiant du texte (documents de l'atelier)
function M.message(id)
	M.dire("message " .. id .. ", tour " .. M.tour());
	cm:trigger_incident(M.joueur, M.cle(id), true, true);
end;

-- la caméra va voir une ville
function M.regarder(nom)
	local r = M.region(nom);
	if not r or cm:is_multiplayer() then return; end;
	local s = r:settlement();
	local x, y, d, b, h = cm:get_camera_position();
	cm:scroll_camera_from_current(true, 3, {s:display_position_x(), s:display_position_y(), d, b, h});
end;

-- fenêtres de choix : une seule par tour, trois tours d'écart sauf urgence. Une règle propose sa fenêtre à chaque tour où elle est utile ; la
-- plus pressante s'ouvre, les autres attendent. choix = {{texte, effet}, ...}
local CASES = {"FIRST", "SECOND", "THIRD", "FOURTH"};
local proposees = {};
local reponses = {};
function M.proposer(id, priorite, urgente, choix)
	table.insert(proposees, {id = id, priorite = priorite, urgente = urgente});
	M.reponse(id, choix);
end;
function M.reponse(id, choix) reponses[M.cle(id)] = choix; end;
local function ouvrir()
	table.sort(proposees, function(a, b) return a.priorite > b.priorite; end);
	local recente = M.etat.fenetre and M.tour() - M.etat.fenetre < 3;
	for i = 1, #proposees do
		local p = proposees[i];
		if p.urgente or not recente then
			local d = cm:create_dilemma_builder(M.cle(p.id));
			local contenu = cm:create_payload();
			local choix = reponses[M.cle(p.id)];
			for j = 1, #choix do
				contenu:text_display(M.cle(choix[j][1]));
				d:add_choice_payload(CASES[j], contenu);
				contenu:clear();
			end;
			M.etat.fenetre = M.tour();
			M.dire("fenetre " .. p.id .. ", tour " .. M.tour());
			cm:launch_custom_dilemma_from_builder(d, M.faction(M.joueur));
			break;
		end;
	end;
	proposees = {};
end;

-- les règles s'inscrivent ici : depart (partie neuve), charge (chaque chargement), tour, fin (fin du tour du joueur), bataille(b)
M.regles = {};
function M.inscrire(regle) table.insert(M.regles, regle); end;
local function appeler(moment, ...)
	for i = 1, #M.regles do
		local r = M.regles[i];
		if r[moment] then M.essayer(r.nom .. "." .. moment, r[moment], ...); end;
	end;
end;

-- la dernière bataille : qui y était, qui a gagné. Rend nil si personne ne s'est battu (retraite avant combat)
local function lire_bataille()
	local pb = cm:model():pending_battle();
	if pb:is_null_interface() or not pb:has_been_fought() then return nil; end;
	local attaque = cm:pending_battle_cache_attacker_victory();
	local defense = cm:pending_battle_cache_defender_victory();
	if attaque == defense then return nil; end;
	local b = {gagnants = {}, perdants = {}, chefs_gagnants = {}, chefs_perdants = {}};
	local function noter(n, lire, gagne)
		for i = 1, n do
			local perso, _, faction = lire(cm, i);
			b[gagne and "gagnants" or "perdants"][faction] = true;
			b[gagne and "chefs_gagnants" or "chefs_perdants"][perso] = true;
		end;
	end;
	noter(cm:pending_battle_cache_num_attackers(), cm.pending_battle_cache_get_attacker, attaque);
	noter(cm:pending_battle_cache_num_defenders(), cm.pending_battle_cache_get_defender, defense);
	return b;
end;

cm:add_first_tick_callback(function()
	if cm:get_campaign_name() ~= M.CAMPAGNE or cm:is_multiplayer() then return; end;
	for i = 1, #M.JOUEURS do
		local f = M.faction(M.JOUEURS[i]);
		if f and f:is_human() then M.joueur = M.JOUEURS[i]; end;
	end;
	if not M.joueur then M.dire("le joueur n'est pas Montfort : regles inertes"); return; end;
	local neuve = not M.etat.commence;
	M.etat.commence = true;

	local function mon_tour(context) return context:faction():name() == M.joueur; end;
	core:add_listener(M.cle("turn_start"), "FactionTurnStart", mon_tour, function()
		M.essayer("ordres", redonner_les_ordres);
		if M.tour() > 1 then appeler("tour", M.tour()); M.essayer("fenetre", ouvrir); end;
	end, true);
	core:add_listener(M.cle("turn_end"), "FactionTurnEnd", mon_tour, function() appeler("fin", M.tour()); end, true);
	core:add_listener(M.cle("battle"), "BattleCompleted", true, function()
		local b = M.essayer("lire_bataille", lire_bataille);
		-- le jeu range les blessés et les armées détruites juste après l'événement
		if b then cm:callback(function() appeler("bataille", b); end, 0.5); end;
	end, true);
	core:add_listener(M.cle("choice"), "DilemmaChoiceMadeEvent", function(context) return reponses[context:dilemma()] ~= nil; end, function(context)
		local c = reponses[context:dilemma()][context:choice() + 1];
		M.dire("choix " .. context:dilemma() .. " " .. context:choice());
		if c and c[2] then M.essayer(context:dilemma(), c[2]); end;
	end, true);

	M.essayer("ordres", redonner_les_ordres);
	appeler("charge");
	if neuve then appeler("depart"); end;
	M.dire("pret, joueur " .. M.joueur .. ", tour " .. M.tour());
end);
