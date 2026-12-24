"""
Verifier for Data Engineering Assignment 1 (SQL analytics).
Loads the schema + seed into an in-memory SQLite DB, runs the analytics queries,
and checks the numbers by hand. Run:  python data-engineering/sql/verify.py
(pytest-compatible: functions named test_* with asserts.)
"""

import os
import sqlite3

HERE = os.path.dirname(os.path.abspath(__file__))


def _conn():
    con = sqlite3.connect(":memory:")
    with open(os.path.join(HERE, "schema_and_seed.sql")) as f:
        con.executescript(f.read())
    return con


def test_total_and_monthly_revenue():
    con = _conn()
    rows = dict(con.execute("""
        SELECT strftime('%Y-%m', o.order_date) m, SUM(p.price*oi.quantity)
        FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
        JOIN products p ON p.product_id=oi.product_id GROUP BY m""").fetchall())
    assert rows["2025-01"] == 57500
    assert rows["2025-02"] == 185500
    assert rows["2025-03"] == 100700
    assert sum(rows.values()) == 343700


def test_top_clv_customer():
    con = _conn()
    name, clv = con.execute("""
        SELECT c.name, SUM(p.price*oi.quantity) clv
        FROM customers c JOIN orders o ON o.customer_id=c.customer_id
        JOIN order_items oi ON oi.order_id=o.order_id
        JOIN products p ON p.product_id=oi.product_id
        GROUP BY c.customer_id ORDER BY clv DESC LIMIT 1""").fetchone()
    assert name == "Chen" and clv == 130500


def test_recursive_hierarchy_has_five_nodes():
    con = _conn()
    n = con.execute("""
        WITH RECURSIVE tree(id,name,depth) AS (
            SELECT category_id,name,0 FROM categories WHERE parent_id IS NULL
            UNION ALL
            SELECT c.category_id,c.name,t.depth+1
            FROM categories c JOIN tree t ON c.parent_id=t.id)
        SELECT COUNT(*) FROM tree""").fetchone()[0]
    assert n == 5


def test_above_state_average_customers():
    con = _conn()
    names = {r[0] for r in con.execute("""
        WITH spend AS (
            SELECT c.customer_id id, c.name, c.state, SUM(p.price*oi.quantity) total
            FROM customers c JOIN orders o ON o.customer_id=c.customer_id
            JOIN order_items oi ON oi.order_id=o.order_id
            JOIN products p ON p.product_id=oi.product_id GROUP BY c.customer_id)
        SELECT name FROM spend s
        WHERE total > (SELECT AVG(total) FROM spend s2 WHERE s2.state=s.state)
    """).fetchall()}
    assert names == {"Asha", "Chen"}


if __name__ == "__main__":
    for name, fn in sorted(globals().items()):
        if name.startswith("test_") and callable(fn):
            fn()
            print(f"PASS {name}")
    print("All SQL analytics checks passed.")
