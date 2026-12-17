-- add height_under_signal attribute to signalo_db.sign
ALTER TABLE signalo_db.sign
ADD COLUMN height_under_signal numeric(8,3);

-- add azimut attribute to signalo_db.support
-- add no_signs attribute to signalo_db.support
ALTER TABLE signalo_db.support
ADD COLUMN azimut integer, support_without_signs boolean;

COMMENT ON COLUMN signalo_db.support.azimut
    IS 'Azimut of the support - use in case support has no signs';

COMMENT ON COLUMN signalo_db.support.support_without_signs
    IS 'Indicates if the support has no signs - triggers different symbology based on support.azimut';
