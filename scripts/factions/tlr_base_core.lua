-- tlr_base_core.lua : le tableau électrique des factions. Charge les systèmes de CA depuis LEUR dossier, sans en copier aucun, un peuple à la fois.
-- Rien n'a été vu en jeu : éprouvé hors du jeu, avec les vrais fichiers de CA.
--
-- Branchement, dans scripting.lua, après cm:require_path_to_campaign_folder() :
--		package.path = package.path .. ";" .. cm:get_campaign_folder() .. "/?.lua";
--		require("tlr_base/tlr_base_core");
--		TLR_BASE.brancher({"common", "brt", "grn"});		-- un nom de plus = un peuple de plus
--
-- Un module (tlr_base_<nom>.lua) décrit son peuple avec TLR_BASE.famille{...} :
--		cultures	il ne démarre que si l'une d'elles est sur la carte (absent = toujours)
--		fichiers	les fichiers de CA, dans l'ordre de CA ; {nom, si = clé de faction} quand le fichier suppose une faction précise
--		donnees		nos données dans les tables de CA, après le chargement et avant le départ (reçoit la carte, tlr_base_map.lua)
--		avant, neuve, depart	listes d'étapes {nom, appel, si = clé de faction} : avant le premier instant, partie neuve seulement, chaque chargement
--		appel : une fonction, ou le nom de celle de CA ("waaagh:add_waaagh_listeners")
TLR_BASE = TLR_BASE or {familles = {}, ordre = {}, fautes = {}};
local B = TLR_BASE;
-- Les scripts de campagne ne vivent pas dans _G (CA y range seulement campaign_env) : les fonctions de CA se cherchent dans l environnement de ce fichier
local ENV = getfenv(1);

function B.dire(t) out("[TLR_BASE] " .. tostring(t)); end;
function B.faute(ou, e)
	table.insert(B.fautes, ou .. " : " .. tostring(e));
	script_error("[TLR_BASE] " .. ou .. " : " .. tostring(e));
end;

-- Certains fichiers de CA inscrivent eux-mêmes leur premier tour dès le chargement, sans vérifier que leur faction existe (Dechala) : une erreur y
-- couperait tous les scripts suivants. Pendant le chargement, ces inscriptions passent donc par nous : protégées, et sautées si « garde » dit non.
local INSCRIPTIONS = {"add_pre_first_tick_callback", "add_first_tick_callback", "add_post_first_tick_callback", "add_first_tick_callback_new",
	"add_first_tick_callback_sp_new", "add_first_tick_callback_sp_each", "add_first_tick_callback_mp_new", "add_first_tick_callback_mp_each"};
function B.charger(nom, force, garde)
	local avant = {};
	for _, n in ipairs(INSCRIPTIONS) do
		local vraie = cm[n];
		avant[n] = rawget(cm, n) or false;
		cm[n] = function(self, f)
			return vraie(self, function(...)
				if garde and not garde() then return; end;
				local ok, e = pcall(f, ...);
				if not ok then B.faute("premier tour inscrit par " .. nom, e); end;
			end);
		end;
	end;
	local ok, e = pcall(force and force_require or require, nom);
	for _, n in ipairs(INSCRIPTIONS) do cm[n] = avant[n] or nil; end;
	if not ok then B.faute("chargement de " .. nom, e); end;
	return ok;
end;

-- "a:b" ou "f" -> fonction prête à appeler, nil si CA ne l'a pas
function B.trouver(nom)
	local objet, methode = string.match(nom, "^([%w_]+):([%w_]+)$");
	if not objet then
		local f = ENV[nom];
		return is_function(f) and f or nil;
	end;
	local o = ENV[objet];
	if not is_table(o) or not is_function(o[methode]) then return nil; end;
	return function() return o[methode](o); end;
end;

function B.presente(cle)
	local f = cm:get_faction(cle);
	return f and not f:is_null_interface() and f or nil;
end;
function B.culture_presente(cultures)
	local l = cm:get_faction_list();
	for i = 0, l:num_items() - 1 do
		local c = l:item_at(i):culture();
		for j = 1, #cultures do
			if c == cultures[j] then return true; end;
		end;
	end;
	return false;
end;
-- ajoute à une liste de CA les clés qui n'y sont pas
function B.ajouter(liste, cles)
	for i = 1, #cles do
		local vu = false;
		for j = 1, #liste do vu = vu or liste[j] == cles[i]; end;
		if not vu then table.insert(liste, cles[i]); end;
	end;
end;
-- garde d'une liste de CA les factions présentes
function B.garder_presentes(liste)
	local r = {};
	for i = 1, #liste do
		if B.presente(liste[i]) then table.insert(r, liste[i]); end;
	end;
	return r;
end;

-- étape commune à plusieurs peuples (cultes des démons) : démarrée une seule fois, par le premier module présent
B.fait = {};
function B.une_fois(appel)
	if B.fait[appel] then return; end;
	B.fait[appel] = true;
	local f = B.trouver(appel);
	if not f then error(appel .. " introuvable"); end;
	f();
end;

function B.famille(f) B.familles[f.nom] = f; end;

local function etapes(moment)
	for i = 1, #B.ordre do
		local fam = B.familles[B.ordre[i]];
		if fam and (not fam.cultures or B.culture_presente(fam.cultures)) then
			for _, e in ipairs(fam[moment] or {}) do
				local ou = fam.nom .. ", " .. e[1];
				if e.si and not B.presente(e.si) then
					B.dire(ou .. " : passe, " .. e.si .. " absente");
				else
					local f = is_function(e[2]) and e[2] or B.trouver(e[2]);
					if not f then
						B.faute(ou, tostring(e[2]) .. " introuvable");
					else
						local ok, r = pcall(f);
						if ok then B.dire(ou .. " : demarre"); else B.faute(ou, r); end;
					end;
				end;
			end;
		elseif fam then
			B.dire(fam.nom .. " : peuple absent, rien ne demarre (" .. moment .. ")");
		end;
	end;
end;

-- Une erreur dans un écouteur ne doit pas couper l'évènement pour tous les autres. La boucle de CA n'est pas remplacée : chaque condition et
-- chaque action est seulement enveloppée, à l'inscription, et pour celles déjà inscrites
local deja = {};
local function envelopper(nom, evenement, f)
	if not is_function(f) then return f; end;
	return function(context)
		local ok, r = pcall(f, context);
		if ok then return r; end;
		local cle = tostring(evenement) .. "|" .. tostring(nom) .. "|" .. string.sub(tostring(r), 1, 160);
		if not deja[cle] then deja[cle] = true; B.faute("ecouteur " .. tostring(nom) .. " sur " .. tostring(evenement), r); end;
		return false;
	end;
end;
local function proteger_les_ecouteurs()
	if not (core and is_table(core.event_listeners) and is_function(core.add_listener)) then
		B.faute("protection des ecouteurs", "core.add_listener absent");
		return;
	end;
	for evenement, liste in pairs(core.event_listeners) do
		for _, e in ipairs(liste) do
			e.condition = envelopper(e.name, evenement, e.condition);
			e.callback = envelopper(e.name, evenement, e.callback);
		end;
	end;
	local inscrire = core.add_listener;
	core.add_listener = function(self, nom, evenement, condition, action, ...)
		return inscrire(self, nom, evenement, envelopper(nom, evenement, condition), envelopper(nom, evenement, action), ...);
	end;
end;

function B.brancher(noms)
	if B.branche then B.faute("brancher", "appele deux fois"); return; end;
	B.branche = true;
	proteger_les_ecouteurs();
	B.charger("tlr_base/tlr_base_map");
	local carte = (B.cartes or {})[cm:get_campaign_name()];
	if not carte then B.faute("carte", "aucune donnee pour " .. tostring(cm:get_campaign_name())); carte = {}; end;
	B.carte = carte;
	for i = 1, #noms do
		if B.charger("tlr_base/tlr_base_" .. noms[i]) and B.familles[noms[i]] then
			local fam = B.familles[noms[i]];
			table.insert(B.ordre, noms[i]);
			for _, f in ipairs(fam.fichiers or {}) do
				local cle, nom = is_table(f) and f.si, is_table(f) and f[1] or f;
				B.charger(nom, fam.force and fam.force[nom], function()
					return (not fam.cultures or B.culture_presente(fam.cultures)) and (not cle or B.presente(cle) ~= nil);
				end);
			end;
			if fam.donnees then
				local ok, e = pcall(fam.donnees, carte);
				if not ok then B.faute(fam.nom .. ", donnees", e); end;
			end;
		end;
	end;
	cm:add_pre_first_tick_callback(function() etapes("avant"); end);
	cm:add_first_tick_callback_new(function() etapes("neuve"); end);
	cm:add_first_tick_callback(function() etapes("depart"); B.dire("pret, " .. #B.fautes .. " faute(s)"); end);
end;
