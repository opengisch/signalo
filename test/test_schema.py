import os
import unittest

import psycopg

# pum drops signalo_app and creates it again on every upgrade, so what is there is fixed
# in place. What is in signalo_db is fixed only by a changelog that replaces it, so
# signalo_db holds the data: its tables, with their indexes and sequences.


class TestSchema(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        pg_service = os.environ.get("PGSERVICE") or "signalo"
        cls.conn = psycopg.connect(f"service={pg_service}", autocommit=True)

    @classmethod
    def tearDownClass(cls):
        cls.conn.close()

    def names(self, sql):
        return [name for (name,) in self.conn.execute(sql).fetchall()]

    def test_signalo_db_holds_tables_indexes_and_sequences_only(self):
        # a view, a materialized view, a foreign table or a composite type is in signalo_app
        relations = self.names("""
            SELECT c.relname || ' (' || c.relkind::text || ')'
            FROM pg_class c
            JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = 'signalo_db'
              AND c.relkind NOT IN ('r', 'i', 'S')
            ORDER BY c.relname
            """)
        self.assertEqual(relations, [])

    def test_functions_are_in_the_app_schema(self):
        functions = self.names("""
            SELECT p.proname
            FROM pg_proc p
            JOIN pg_namespace n ON n.oid = p.pronamespace
            WHERE n.nspname = 'signalo_db'
              AND NOT EXISTS (
                  SELECT 1 FROM pg_depend d WHERE d.objid = p.oid AND d.deptype = 'e'
              )
            ORDER BY p.proname
            """)
        self.assertEqual(functions, [])

    def test_triggers_of_the_tables_are_created_with_the_app(self):
        # A trigger that calls a function of signalo_app is dropped with it, and created
        # again by app/triggers.sql. One that calls a function elsewhere stays behind.
        triggers = self.names("""
            SELECT c.relname || '.' || t.tgname
            FROM pg_trigger t
            JOIN pg_class c ON c.oid = t.tgrelid
            JOIN pg_namespace n ON n.oid = c.relnamespace
            JOIN pg_proc p ON p.oid = t.tgfoid
            JOIN pg_namespace pn ON pn.oid = p.pronamespace
            WHERE n.nspname = 'signalo_db'
              AND NOT t.tgisinternal
              AND pn.nspname <> 'signalo_app'
            ORDER BY 1
            """)
        self.assertEqual(triggers, [])


if __name__ == "__main__":
    unittest.main()
