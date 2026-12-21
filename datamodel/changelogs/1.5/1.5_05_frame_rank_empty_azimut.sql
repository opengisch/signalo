-- Fix: moving a frame to an azimut without frames failed with
-- "null value in column rank", because MAX(rank) of no rows is NULL.
-- The moved frame now gets rank 1 there.

CREATE OR REPLACE FUNCTION signalo_db.ft_reorder_frames_on_support_put_last() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
	BEGIN
	    NEW.rank := (SELECT COALESCE(MAX(rank), 0) + 1 FROM signalo_db.frame WHERE fk_azimut = NEW.fk_azimut);
		RETURN NEW;
	END;
	$$;
