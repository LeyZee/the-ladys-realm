-- tlr_base_emp.lua : Empire (Reikland). Volontairement court : politique des comtes, autorité impériale et troupes d'État ne sont ni chargées ni
-- démarrées (P4) : 37 régions et les autres comtes manquent. L'Ambition prendra leur place.
-- Elspeth et Gelt absents : leur école et leur collège ne démarrent que si leur faction est sur la carte.
TLR_BASE.famille{
	nom = "emp",
	cultures = {"wh_main_emp_empire"},
	fichiers = {"wh3_dlc25_emp_techs", "wh3_dlc25_emperors_decrees", "wh3_dlc25_gunnery_school", "wh3_dlc25_college_of_magic"},
	depart = {
		{"technologies", "emp_techs:initialise"},
		{"decrets", "emperors_decrees:initialise", si = "wh_main_emp_empire"},
		{"ecole d'artillerie", "gunnery_school:initialise", si = "wh_main_emp_wissenland"},
		{"colleges de magie", "college_of_magic:initialise", si = "wh2_dlc13_emp_golden_order"},
	},
};
