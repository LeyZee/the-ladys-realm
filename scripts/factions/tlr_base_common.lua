-- tlr_base_common.lua : ce que toutes les factions partagent. À brancher toujours en premier.
local B = TLR_BASE;

B.famille{
	nom = "common",
	force = {wh_campaign_setup = true, wh_campaign_interventions = true, wh_campaign_help_pages = true},
	fichiers = {
		"wh_campaign_setup", "wh_campaign_interventions", "wh_campaign_help_pages", "scripted_tours/campaign_tours", "wh3_campaign_payload_remapping",
		"wh2_campaign_rites", "wh2_campaign_traits", "wh2_campaign_random_armies", "wh_campaign_ror_recruitment", "wh3_campaign_set_piece_battle_abilities",
		"wh2_campaign_forced_battle_manager", "wh3_campaign_character_initiative_unlocks", "wh3_campaign_faction_initiative_unlocks",
		"wh3_campaign_recruited_unit_health", "wh2_campaign_generated_constants", "wh2_campaign_quest_battle_helper", "wh3_campaign_followers",
		"wh3_campaign_rare_items", "wh3_campaign_item_fusing", "wh3_campaign_corruption", "corruption_swing", "wh3_campaign_ai",
		"wh3_campaign_character_upgrading", "wh3_campaign_scripted_occupation_options", "wh2_campaign_tech_tree_lords", "wh3_campaign_tech_tree",
		"wh3_campaign_mutually_exclusive_techs", "wh3_campaign_climate_change_manager", "wh3_campaign_innate_trait_reset", "wh3_dlc27_pre_battle_challenges",
		"wh3_campaign_sally_out_garrisons", "main_warhammer/wh_quests",
		-- demandés par MIXER, chargés mais jamais démarrés d'ici
		"wh2_campaign_custom_starts", "wh3_campaign_subjugation", "wh3_campaign_grudges_starting_missions", "wh3_main_legendary_characters",
	},
	donnees = function(carte)
		-- technologies à lieu : la table de CA cite des villes des Empires. Seuls nos lieux restent ; les victoires contre un peuple ne changent pas
		if scripted_technology_tree then
			local a_nous = {};
			for tech, region in pairs(carte.lieux_norses or {}) do
				a_nous[region] = a_nous[region] or {};
				a_nous[region][tech] = {culture = "wh_dlc08_nor_norsca", allow_allies = false};
			end;
			scripted_technology_tree.region_mapping = a_nous;
		end;
	end,
	avant = {
		-- trois écouteurs de CA cherchent Mère Ostankya et Yuan Bo à chaque début de tour (piège P1)
		{"ecouteurs sans objet", function()
			if mother_ostankya_features == nil then
				core:remove_listener("region_gdp_leech_mother_ostankya");
				core:remove_listener("create_disciple_army_mother_ostankya");
			end;
			if matters_of_state == nil then core:remove_listener("faction_gdp_leech_yuan_bo"); end;
		end},
		{"rites", "rite_unlock_listeners"},
		{"initiatives de personnage", "initiative_unlock_listeners"},
		{"initiatives de faction", "faction_initiatives_unlocker:initiatives_unlocker_listeners"},
		{"suivants", "load_followers"},
		{"objets rares", "load_rare_items"},
		{"fusion d'objets", "item_fusing_listener"},
	},
	neuve = {
		{"diplomatie par defaut", "apply_default_diplomacy"},
		-- la table campaign_group_members doit déjà citer notre campagne, sinon erreur
		{"corruption de depart", "add_starting_corruption"},
		{"revenus de fond de l'ordinateur", "campaign_ai_script:start_background_incomes"},
	},
	depart = {
		{"socle", "setup_wh_campaign"},
		{"batailles de quete", "set_piece_battle_abilities:initialise"},
		{"seigneurs par technologie", "add_tech_tree_lords_listeners"},
		{"batailles forcees", "Forced_Battle_Manager:load_listeners"},
		{"forteresses", function()
			if #(B.carte.forteresses or {}) > 0 then disable_tax_and_public_order_for_regions(B.carte.forteresses); end;
		end},
		{"bascule de corruption", "corruption_swing:setup"},
		{"sante des recrues", "recruited_unit_health:initialise"},
		{"options d'occupation", "scripted_occupation_options:initialise"},
		{"technologies verrouillees", "scripted_technology_tree:start_technology_listeners"},
		{"technologies exclusives", "mutually_exclusive_techs:initialise"},
		{"trait inne", "innate_trait_reset:initialise"},
		{"ordinateur", "campaign_ai_script:setup_listeners"},
		{"assujettissement", "subjugation:initialise"},
		{"amelioration des personnages", "CUS:initialise"},
		{"heros legendaires", "character_unlocking:setup_legendary_hero_unlocking"},
		{"defis d'avant-bataille", "pre_battle_challenges:initialise"},
		-- objets des seigneurs légendaires : les missions de CA visent un personnage ou une ville des Empires, donc échoueraient ici. Au rang prévu
		-- par CA, l'objet est donné. Seules restent des missions celles de carte.quetes, qui ne demandent aucun lieu
		{"objets des seigneurs", function()
			local de_ca, gardees, donnes = set_up_rank_up_listener, {}, 0;
			for _, m in ipairs(B.carte.quetes or {}) do gardees[m] = true; end;
			set_up_rank_up_listener = function(quetes, seigneur, aide)
				local l = {};
				for i = 1, #quetes do
					local q = quetes[i];
					if q[3] and not gardees[q[3]] then q = {"reward", q[2]}; donnes = donnes + 1; end;
					l[i] = q;
				end;
				de_ca(l, seigneur, aide);
			end;
			local ok, e = pcall(q_setup);
			set_up_rank_up_listener = de_ca;
			if not ok then error(e, 0); end;
			B.dire("objets donnes au rang : " .. donnes);
		end},
	},
};
