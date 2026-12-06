let db = $"($env.HOME)/.claude/cost.db"
if not ($db | path exists) { print '$0.00'; exit }
# `-cmd ".timeout"`, not `PRAGMA busy_timeout`, which prints its value as an extra row.
# A sqlite error exits non-zero, which hides the module instead of showing a wrong $0.00.
^sqlite3 -cmd ".timeout 5000" $db "SELECT printf('$%.2f', coalesce(sum(cost_usd), 0)) FROM monthly_cost WHERE month = strftime('%Y-%m', 'now', 'localtime');"
