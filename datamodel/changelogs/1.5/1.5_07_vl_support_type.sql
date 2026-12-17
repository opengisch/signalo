-- add new support type
INSERT INTO signalo_db.vl_support_type (id, active, value_fr, value_de)
VALUES (19, true, 'support balise (7.05, 7.06)', 'Leitpfosten (7.05, 7.06)');

UPDATE TABLE signalo_db.vl_support_type
SET value_de = 'borne d''ilôt noir-jaune (7.08)', value_de = 'Inselpfosten schwarz-gelb (7.08)'
WHERE id = 17;  

INSERT INTO signalo_db.vl_support_type (id, active, value_fr, value_de)
VALUES (20, true, 'borne d''ilôt noir-blanc (7.08)', 'Leitpfosten schwarz-weiss (7.08)'); 

INSERT INTO signalo_db.vl_support_type (id, active, value_fr, value_de)
VALUES (21, true, 'séparateur de trafic (7.09)', 'Verkehrsteiler (7.09)'); 

