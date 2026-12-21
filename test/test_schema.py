import os
import unittest

import psycopg


class TestSchema(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        pg_service = os.environ.get("PGSERVICE") or "signalo"
        cls.conn = psycopg.connect(f"service={pg_service}")

    @classmethod
    def tearDownClass(cls):
        cls.conn.close()

    def test_functions_are_in_the_app_schema(self):
        # pum drops signalo_app and creates it again on every upgrade, so a function there is
        # fixed in place. One in signalo_db is fixed only by a changelog that replaces it.
        functions = self.conn.execute("""
            SELECT p.proname
            FROM pg_proc p
            JOIN pg_namespace n ON n.oid = p.pronamespace
            WHERE n.nspname = 'signalo_db'
              AND NOT EXISTS (
                  SELECT 1 FROM pg_depend d WHERE d.objid = p.oid AND d.deptype = 'e'
              )
            ORDER BY p.proname
            """).fetchall()
        self.assertEqual([name for (name,) in functions], [])


if __name__ == "__main__":
    unittest.main()
