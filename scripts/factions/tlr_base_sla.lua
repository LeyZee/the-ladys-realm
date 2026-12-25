-- tlr_base_sla.lua : les trois cours de Slaanesh (N'Kari, le Masque, Dechala). Aucune région citée par CA ; ses clés de faction sont gardées.
TLR_BASE.famille{
	nom = "sla",
	cultures = {"wh3_main_sla_slaanesh"},
	fichiers = {
		"wh3_campaign_slaanesh_devotees", "wh3_campaign_slaanesh_seductive_influence", "wh3_campaign_daemon_cults", "wh3_campaign_greater_daemons",
		"wh3_campaign_unholy_manifestations", "wh3_dlc27_eternal_dance", "wh3_dlc27_dechala_decadence", {"wh3_dlc27_dechala_settlement_exploitation", si = "wh3_dlc27_sla_the_tormentors"},
		"wh3_dlc27_dechala_marks_of_cruelty", "wh3_dlc27_dechala_daemonic_influence", "wh3_dlc27_dechala_daemonic_units",
	},
	depart = {
		{"fideles", "setup_slaanesh_devotees"},
		{"influence", "Seductive_Influence:initialise"},
		-- commun à Slaanesh et Tzeentch : le premier des deux modules branchés le démarre
		{"cultes demoniaques", function() TLR_BASE.une_fois("setup_daemon_cults"); end},
		{"grands demons", function() TLR_BASE.une_fois("greater_daemons:setup_greater_daemons"); end},
		{"danse eternelle", "eternal_dance:initialise", si = "wh3_dlc27_sla_masque_of_slaanesh"},
		{"exploitation des villes", "settlement_exploitation:initialise", si = "wh3_dlc27_sla_the_tormentors"},
		{"marques de cruaute", "marks_of_cruelty:initialise", si = "wh3_dlc27_sla_the_tormentors"},
		{"influence de Dechala", "dechala_daemonic_influence:initialize", si = "wh3_dlc27_sla_the_tormentors"},
		{"unites de Dechala", "dechala_daemonic_units:initialise", si = "wh3_dlc27_sla_the_tormentors"},
	},
};
