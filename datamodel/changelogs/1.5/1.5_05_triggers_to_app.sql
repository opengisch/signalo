-- The trigger functions move to signalo_app, which pum creates again on every
-- upgrade, so that a fix to one needs no changelog. app/triggers.sql creates
-- them there with their triggers.

DROP TRIGGER tr_frame_on_delete_reorder ON signalo_db.frame;
DROP TRIGGER tr_frame_on_update_azimut_reorder ON signalo_db.frame;
DROP TRIGGER tr_frame_on_update_azimut_reorder_prepare ON signalo_db.frame;
DROP TRIGGER tr_sign_on_delete_reorder ON signalo_db.sign;
DROP TRIGGER tr_sign_on_update_prevent_fk_frame ON signalo_db.sign;

DROP FUNCTION signalo_db.ft_reorder_frames_on_support();
DROP FUNCTION signalo_db.ft_reorder_frames_on_support_put_last();
DROP FUNCTION signalo_db.ft_reorder_signs_in_frame();
DROP FUNCTION signalo_db.ft_sign_prevent_fk_frame_update();
