# E-commerce SQL analytics

Eight business questions about an online shop, answered in SQL, with a script that checks every answer.

| Question | Technique |
|---|---|
| How much did we sell each month, and did it grow? | `LAG()` |
| What is the best seller in each category? | `RANK() ... PARTITION BY` |
| Who are the high, medium and low value customers? | `GROUP BY` with `CASE` |
| Who spends more than the average shopper in their state? | Correlated subquery |
| How do the categories nest? | Recursive CTE |
| What is the trend without the daily spikes? | 7-day window with `ROWS BETWEEN` |
| How long since each customer's last order? | `LAG()` on dates |
| What share of revenue came from each month? | `SUM() OVER` |

## Run it

```
python verify.py
```

It loads `schema_and_seed.sql` into an in-memory SQLite database, runs `analytics_queries.sql` and checks the numbers. It needs Python 3 and nothing else.

The data is a small made-up shop, small enough to check by hand. Its tables follow the shape of the public Olist Brazilian e-commerce dataset, so the queries should carry over with little change.

## About this repo

This is a worked project based on a Tutedude course, and I am still studying it. It is coursework, not original research, and nothing here was submitted to the course.
