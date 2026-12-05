"""Print the local planning model; no network or AWS operations."""
import json
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

model = json.loads(Path(__file__).with_name("estimate.json").read_text())
total = Decimal("0")
for item in model["items"]:
    cost = Decimal(item["quantity"]) * Decimal(item["unit_rate"])
    total += cost
    print(f'{item["name"]}: USD {cost:.5f}')

def money(value):
    return value.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

print(f"Monthly total: USD {money(total)} (unrounded: {total})")
print(f"Annual total: USD {money(total * 12)}")
