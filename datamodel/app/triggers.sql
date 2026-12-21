-- The triggers of the tables of signalo_db. Their functions are here, so that pum
-- creates them again on every upgrade: a fix to one needs no changelog.

CREATE FUNCTION signalo_app.ft_reorder_frames_on_support() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    DECLARE
        _rank integer := 1;
        _frame record;
    BEGIN
        FOR _frame IN (SELECT * FROM signalo_db.frame WHERE fk_azimut = OLD.fk_azimut ORDER BY rank ASC)
        LOOP
            UPDATE signalo_db.frame SET rank = _rank WHERE id = _frame.id;
            _rank = _rank + 1;
        END LOOP;
        RETURN OLD;
    END;
    $$;

CREATE FUNCTION signalo_app.ft_reorder_frames_on_support_put_last() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    BEGIN
        -- 1 on an azimut without frames, where MAX(rank) is NULL
        NEW.rank := (SELECT COALESCE(MAX(rank), 0) + 1 FROM signalo_db.frame WHERE fk_azimut = NEW.fk_azimut);
        RETURN NEW;
    END;
    $$;

CREATE FUNCTION signalo_app.ft_reorder_signs_in_frame() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    DECLARE
        _rank integer := 1;
        _sign record;
    BEGIN
        FOR _sign IN (SELECT * FROM signalo_db.sign WHERE fk_frame = OLD.fk_frame ORDER BY rank ASC)
        LOOP
            UPDATE signalo_db.sign SET rank = _rank WHERE id = _sign.id;
            _rank = _rank + 1;
        END LOOP;
        RETURN OLD;
    END;
    $$;

CREATE FUNCTION signalo_app.ft_sign_prevent_fk_frame_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    BEGIN
        RAISE EXCEPTION 'A sign cannot be reassigned to another frame.';
    END;
    $$;

CREATE TRIGGER tr_frame_on_delete_reorder
    AFTER DELETE ON signalo_db.frame
    FOR EACH ROW
    EXECUTE FUNCTION signalo_app.ft_reorder_frames_on_support();
COMMENT ON TRIGGER tr_frame_on_delete_reorder ON signalo_db.frame IS 'Trigger: update frames order after deleting one.';

CREATE TRIGGER tr_frame_on_update_azimut_reorder
    AFTER UPDATE OF fk_azimut ON signalo_db.frame
    FOR EACH ROW
    WHEN (OLD.fk_azimut <> NEW.fk_azimut)
    EXECUTE FUNCTION signalo_app.ft_reorder_frames_on_support();
COMMENT ON TRIGGER tr_frame_on_update_azimut_reorder ON signalo_db.frame IS 'Trigger: update frames order after changing azimut.';

CREATE TRIGGER tr_frame_on_update_azimut_reorder_prepare
    BEFORE UPDATE OF fk_azimut ON signalo_db.frame
    FOR EACH ROW
    WHEN (OLD.fk_azimut <> NEW.fk_azimut)
    EXECUTE FUNCTION signalo_app.ft_reorder_frames_on_support_put_last();
COMMENT ON TRIGGER tr_frame_on_update_azimut_reorder_prepare ON signalo_db.frame IS 'Trigger: after changing azimut, adapt rank be last on new azimut';

CREATE TRIGGER tr_sign_on_delete_reorder
    AFTER DELETE ON signalo_db.sign
    FOR EACH ROW
    EXECUTE FUNCTION signalo_app.ft_reorder_signs_in_frame();
COMMENT ON TRIGGER tr_sign_on_delete_reorder ON signalo_db.sign IS 'Trigger: update signs order after deleting one.';

CREATE TRIGGER tr_sign_on_update_prevent_fk_frame
    BEFORE UPDATE OF fk_frame ON signalo_db.sign
    FOR EACH ROW
    WHEN (NEW.fk_frame <> OLD.fk_frame)
    EXECUTE FUNCTION signalo_app.ft_sign_prevent_fk_frame_update();
