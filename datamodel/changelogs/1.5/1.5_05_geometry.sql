-- add Z dimension to support geometry
ALTER TABLE signalo_db.support
ALTER COLUMN geometry TYPE geometry(PointZ, 2056)
USING ST_Force3D(geometry);