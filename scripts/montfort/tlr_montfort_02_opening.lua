-- tlr_montfort_02_opening.lua : pillards du tour 1, Grom devant Viefin, marche de Kemmler au tour 5. Écrit à blanc, rien vu en jeu.
-- Règle commune aux deux sièges : l'armée est tenue sur place par le script et c'est le compte à rebours annoncé qui décide, jamais le combat
-- de l'ordinateur. Si le duc est sur place le dernier jour, la ville tient et l'armée ennemie retrouve sa liberté.
local M = TLR_MONTFORT;

local PILLARDS = {x = 87, y = 37, general = "wh_main_grn_goblin_great_shaman",	-- (1048, 510) sur la grande carte, à un demi-tour du duc
	unites = "wh_main_grn_inf_goblin_spearmen,wh_main_grn_inf_goblin_spearmen,wh3_main_grn_inf_goblins_sword_shield,wh_main_grn_cav_goblin_wolf_riders_0"};
local FIN_VIEFIN, DEPART_KEMMLER, FIN_ZIFLIN = 4, 5, 10;
local REPOS_KEMMLER = 5;				-- tours sans marcher après une défaite devant les nains
local GARDE_PIERRE_NOIRE = 6;			-- unités laissées à la Pierre Noire quand Kemmler part
local RELEVES = {"wh_main_vmp_inf_skeleton_warriors_0", "wh_main_vmp_inf_skeleton_warriors_1"};		-- par tour de siège
local HOTE_KEMMLER = 11;				-- son armée au départ, seigneur compris : les relèves la complètent, sans s'ajouter à ce qu'il recrute lui-même
local HOTE_NAINS = 8;					-- les nains recrutent jusqu'à 20 unités avant le tour 7 (lu en jeu) : pendant le siège, ils n'en gardent que huit
-- le vœu du chevalier : sans lui, l'entretien des chevaliers triple. CA ne le donne au départ qu'à trois seigneurs (wh_dlc07_vows.lua)
local VOEUX = {"wh_dlc07_trait_brt_knights_vow_knowledge_pledge", "wh_dlc07_trait_brt_knights_vow_order_pledge", "wh_dlc07_trait_brt_knights_vow_chivalry_pledge"};
local VOEU_COMPLET = 6;
local MERCI_VIEFIN = {"wh_dlc07_brt_inf_spearmen_at_arms_1", "wh_main_brt_inf_peasant_bowmen"};

-- pose le chef d'une faction près d'une ville, s'il n'y est pas déjà
local function poser_devant(cle, nom)
	local c = M.chef(cle);
	if not c then return false; end;
	if M.pres(c, M.region(nom):settlement(), 6) then return true; end;
	for _, distance in ipairs({4, 6, 9}) do
		local x, y = cm:find_valid_spawn_location_for_character_from_settlement(cle, M.lieu(nom), false, true, distance);
		if x > -1 then cm:teleport_to(M.ref(c), x, y); return true; end;
	end;
	M.dire("aucune case libre devant " .. nom);
	return false;
end;

local function duc_sur_place(nom)
	local d = M.chef(M.joueur);
	return d and (M.dans(d, nom) or M.pres(d, M.region(nom):settlement(), 8));
end;

-- après le dernier jour, le duc présent : l'ennemi rôde-t-il encore devant la ville ?
local function encore_la(cle, nom)
	local c = M.chef(cle);
	return c and M.pres(c, M.region(nom):settlement(), 12);
end;

local function fin_viefin(sauvee)
	local E = M.etat;
	E.viefin = sauvee and "sauvee" or "tombee";
	M.tenir(M.GROM, false);
	if sauvee then
		local d = M.chef(M.joueur);
		if d then M.ajouter(d, MERCI_VIEFIN); end;
		M.message("viefin_saved");
	else
		cm:transfer_region_to_faction(M.lieu("viefin"), M.GROM);
		M.message("viefin_lost");
	end;
end;

local function fin_ziflin(sauvee)
	local E = M.etat;
	E.ziflin = sauvee and "sauve" or "tombe";
	M.tenir(M.NAINS, false);
	if sauvee then
		E.repos_kemmler = M.tour() + REPOS_KEMMLER;
		M.tenir(M.KEMMLER, true);
		cm:apply_dilemma_diplomatic_bonus(M.joueur, M.NAINS, 6);
		M.message("ziflin_saved");
	else
		M.tenir(M.KEMMLER, false);
		cm:transfer_region_to_faction(M.lieu("karak_ziflin"), M.KEMMLER);
		M.message("ziflin_lost");
	end;
	core:trigger_event("ScriptEventMontfortZiflin");
end;

local function vider_pierre_noire()
	local garnison = cm:get_armed_citizenry_from_garrison(M.region("blackstone_post"):garrison_residence());
	if not garnison or garnison:is_null_interface() then return; end;
	M.reduire(garnison:unit_list(), GARDE_PIERRE_NOIRE);
end;

local function epuiser_nains()
	local n = M.chef(M.NAINS);
	if n then M.reduire(n:military_force():unit_list(), HOTE_NAINS); end;
end;

local function relever_kemmler(k, tour_de_siege)
	local manque = HOTE_KEMMLER + #RELEVES * tour_de_siege - M.nombre(k);
	local liste = {};
	for i = 1, math.min(manque, #RELEVES) do liste[i] = RELEVES[i]; end;
	if #liste > 0 then M.ajouter(k, liste); end;
end;

-- une seconde après le début, pour laisser passer le script de CA s'il est chargé : ce qu'il a déjà donné n'est pas donné deux fois
local function donner_voeu()
	local f = M.faction(M.joueur);
	if not f or not f:has_faction_leader() then return; end;
	local c = f:faction_leader();
	for i = 1, #VOEUX do if c:trait_points(VOEUX[i]) >= VOEU_COMPLET then return; end; end;
	for _ = c:trait_points(VOEUX[1]) + 1, VOEU_COMPLET do cm:force_add_trait(M.ref(c), VOEUX[1], false, 1); end;
	M.dire("voeu du chevalier donne au duc");
end;

M.inscrire({
	nom = "ouverture",

	depart = function()
		local E = M.etat;
		cm:callback(function() M.essayer("voeu", donner_voeu); end, 1);
		-- les pillards : tenus ce tour-ci, laissés à l'ordinateur ensuite
		local x, y = cm:find_valid_spawn_location_for_character_from_position(M.GROM, PILLARDS.x, PILLARDS.y, false, 1);
		if x > -1 then
			cm:create_force_with_general(M.GROM, PILLARDS.unites, M.lieu("montfort"), x, y, "general", PILLARDS.general, "", "", "", "", false,
				function(cqi)
					E.pillards = cqi;
					cm:apply_effect_bundle_to_characters_force(M.SANS_ENTRETIEN, cqi, 0);
				end);
		else
			M.dire("pillards : aucune case libre en " .. PILLARDS.x .. ", " .. PILLARDS.y);
		end;
		M.guerre(M.GROM, M.joueur);
		if M.a_moi("viefin") and poser_devant(M.GROM, "viefin") then
			E.viefin = "siege";
			M.tenir(M.GROM, true);
		else
			M.dire("Viefin n'est pas au joueur : pas de siege");
		end;
		-- Kemmler et les nains attendent leur heure
		M.tenir(M.KEMMLER, true);
		M.tenir(M.NAINS, true);
		M.message("opening");
		if E.viefin == "siege" then M.message("viefin_siege"); end;
	end,

	tour = function(t)
		local E = M.etat;
		-- Grom parti ou détruit sans bataille du joueur : Viefin est sauvée
		if E.viefin == "siege" then
			if not M.a_moi("viefin") then E.viefin = "tombee"; M.tenir(M.GROM, false);
			elseif not M.chef(M.GROM) then fin_viefin(true); end;
		elseif E.viefin == "duc" then
			if not M.a_moi("viefin") then E.viefin = "tombee"; M.message("viefin_lost");
			elseif not encore_la(M.GROM, "viefin") then fin_viefin(true); end;
		end;
		if not E.ziflin then
			if t < DEPART_KEMMLER then return; end;
			if M.maitre("karak_ziflin") == M.NAINS and M.maitre("blackstone_post") == M.KEMMLER and poser_devant(M.KEMMLER, "karak_ziflin") then
				E.ziflin = "siege";
				M.guerre(M.KEMMLER, M.NAINS);
				M.guerre(M.KEMMLER, M.joueur);
				M.essayer("vider_pierre_noire", vider_pierre_noire);
				M.essayer("epuiser_nains", epuiser_nains);
				M.message("dwarf_call");
				M.regarder("karak_ziflin");
			else
				-- Kemmler mort, blessé ou chassé avant l'heure : pas de siège, chacun reprend sa vie
				E.ziflin = "evite";
				M.tenir(M.KEMMLER, false);
				M.tenir(M.NAINS, false);
			end;
		elseif E.ziflin == "siege" then
			local k = M.chef(M.KEMMLER);
			if not k then fin_ziflin(true);
			elseif M.maitre("karak_ziflin") ~= M.NAINS then E.ziflin = "tombe"; M.tenir(M.KEMMLER, false);
			else relever_kemmler(k, t - DEPART_KEMMLER); epuiser_nains(); end;
		elseif E.ziflin == "duc" then
			if M.maitre("karak_ziflin") ~= M.NAINS then E.ziflin = "tombe"; M.message("ziflin_lost"); core:trigger_event("ScriptEventMontfortZiflin");
			elseif not encore_la(M.KEMMLER, "karak_ziflin") then fin_ziflin(true); end;
		elseif E.repos_kemmler then
			if t >= E.repos_kemmler then E.repos_kemmler = false; M.tenir(M.KEMMLER, false); end;
		end;
	end,

	fin = function(t)
		local E = M.etat;
		if E.viefin == "siege" and t >= FIN_VIEFIN then
			if duc_sur_place("viefin") then E.viefin = "duc"; M.tenir(M.GROM, false);
			else fin_viefin(false); end;
		end;
		if E.ziflin == "siege" and t >= FIN_ZIFLIN then
			if duc_sur_place("karak_ziflin") then E.ziflin = "duc"; M.tenir(M.KEMMLER, false); M.tenir(M.NAINS, false);
			else fin_ziflin(false); end;
		end;
	end,

	bataille = function(b)
		local E = M.etat;
		-- tour 1 : la victoire sur les pillards rend son mouvement au duc
		if E.pillards and b.chefs_perdants[E.pillards] then
			E.pillards = false;
			local d = M.chef(M.joueur);
			if d and M.tour() == 1 and b.gagnants[M.joueur] then cm:replenish_action_points(M.ref(d)); end;
		end;
		local function battu(cle)
			local f = M.faction(cle);
			return f and b.perdants[cle] and f:has_faction_leader() and b.chefs_perdants[f:faction_leader():command_queue_index()];
		end;
		if (E.viefin == "siege" or E.viefin == "duc") and battu(M.GROM) then fin_viefin(true); end;
		if (E.ziflin == "siege" or E.ziflin == "duc") and battu(M.KEMMLER) then fin_ziflin(true); end;
	end
});
