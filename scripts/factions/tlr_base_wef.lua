-- tlr_base_wef.lua : Elfes sylvains (13 royaumes). L'ambre ne vient que des Chemins-racines, et CA n'y connaît que ses dix forêts : la nôtre se
-- déclare dans tlr_base_map.lua, champ « foret » (mêmes champs que Worldroots.forests).
-- Sans ce champ, les Chemins-racines ne démarrent pas et une ligne au journal dit que l'ambre manque.
local B = TLR_BASE;

B.famille{
	nom = "wef",
	cultures = {"wh_dlc05_wef_wood_elves"},
	fichiers = {"main_warhammer/wh_dlc05_wood_elves", "wh2_dlc16_wef_worldroots", "wh2_dlc16_wef_sisters_forge", "wh2_campaign_confederation_missions"},
	donnees = function(carte)
		Worldroots.forests = carte.foret and {[carte.foret.key] = carte.foret} or {};
		Worldroots.encounters = carte.rencontres_foret or {};
		Worldroots.teleport_rituals_to_regions = carte.racines or {};
		Worldroots.avelorn_invasion_turn = 1000000;
	end,
	depart = {
		{"Elfes sylvains", "Add_Wood_Elves_Listeners"},
		{"Chemins-racines", function()
			if not B.carte.foret then B.dire("pas de foret declaree : aucun elfe ne gagnera d'ambre"); return; end;
			Worldroots:add_worldroots_listeners();
		end},
		{"forge des Soeurs", "add_sisters_forge_listeners", si = "wh2_dlc16_wef_sisters_of_twilight"},
	},
};
