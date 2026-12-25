-- tlr_montfort_06_dead.lua : Kemmler relève les morts, avec les cadavres de CA (9.0). Écrit à blanc, rien vu en jeu.
-- Ses Squelettes se paient en cadavres. Sur notre carte rien n'en donne, car les scripts de CA ne sont pas chargés : il empile son or.
-- On les charge par appel, jamais recopiés. Règles de CA : 500 cadavres au départ et 200 par tour dans sa capitale, puis ceux de chaque bataille
-- (tous s'il gagne, un cinquième s'il perd). La relève du siège (script 2) complète son armée sans s'y ajouter.
-- Ce fichier s'enlève sans toucher aux autres. Ne pas charger ces scripts ailleurs dans le pack : les cadavres compteraient double.
local M = TLR_MONTFORT;

local CA = {"wh3_campaign_climate_change_manager", "wh3_dlc29_vampire_corpses", "wh3_dlc29_vampire_corpses_distribution"};
local complet = true;
package.path = package.path .. ";" .. cm:get_campaign_folder() .. "/?.lua";
for i = 1, #CA do
	local ok, e = pcall(require, CA[i]);
	if not ok then complet = false; M.dire("cadavres : " .. CA[i] .. " non charge, " .. tostring(e)); end;
end;

M.inscrire({
	nom = "morts",

	charge = function()
		if not complet then return; end;
		vampire_corpses:initialise();
		vampire_corpses_distribution:initialise();
		M.dire("cadavres de CA en marche");
	end,

	-- la première défaite contre lui : dire au joueur ce qu'elle nourrit
	bataille = function(b)
		if complet and not M.etat.morts_dits and b.perdants[M.joueur] and b.gagnants[M.KEMMLER] then M.etat.morts_dits = true; M.message("dead_raised"); end;
	end,

	-- la preuve attendue en jeu : son armée grandit et ses cadavres baissent
	tour = function(t)
		local f, k = M.faction(M.KEMMLER), M.chef(M.KEMMLER);
		if not complet or not f or not k or not f:has_home_region() then return; end;
		local r = cm:get_or_create_faction_province_persistent_pooled_resource_manager(f, f:home_region():province()):resource("wh3_dlc29_vmp_corpses");
		M.dire("Kemmler, tour " .. t .. " : " .. M.nombre(k) .. " unites, " .. (r:is_null_interface() and "aucun" or r:value()) .. " cadavres, " .. f:treasury() .. " or");
	end
});
