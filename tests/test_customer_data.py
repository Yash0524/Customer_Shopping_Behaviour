"""Independent checks against the original CSV, using the standard library."""
import csv
import unittest
from collections import defaultdict
from decimal import Decimal
from pathlib import Path
from statistics import median

DATA = Path(__file__).resolve().parents[1] / "data"


def records(filename):
    with (DATA / filename).open(encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle))


class CustomerDataTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.raw = records("customer_shopping_behavior.csv")
        cls.clean = records("cleaned_customer_data.csv")

    def test_grain_and_revenue(self):
        ids = [r["customer_id"] for r in self.clean]
        self.assertEqual(len(ids), 3900)
        self.assertEqual(len(set(ids)), len(ids))
        self.assertEqual(ids, [r["Customer ID"] for r in self.raw])
        self.assertEqual(sum(int(r["purchase_amount"]) for r in self.clean), 233081)

    def test_schema_and_source_values(self):
        columns = {k.lower().replace(" ", "_") for k in self.raw[0]}
        columns -= {"promo_code_used", "purchase_amount_(usd)"}
        columns |= {"purchase_amount", "age_group", "purchase_frequency_days", "customer_segment"}
        self.assertEqual(set(self.clean[0]), columns)
        for raw, clean in zip(self.raw, self.clean, strict=True):
            self.assertTrue(all(clean.values()))
            self.assertEqual(raw["Discount Applied"], raw["Promo Code Used"])
            for field, value in raw.items():
                if field in ("Review Rating", "Promo Code Used"):
                    continue
                key = "purchase_amount" if field == "Purchase Amount (USD)" else field.lower().replace(" ", "_")
                self.assertEqual(clean[key], value)

    def test_imputation(self):
        ratings = defaultdict(list)
        for row in self.raw:
            if row["Review Rating"]:
                ratings[row["Category"]].append(Decimal(row["Review Rating"]))
        medians = {category: median(values) for category, values in ratings.items()}
        self.assertEqual(sum(not r["Review Rating"] for r in self.raw), 37)
        for raw, clean in zip(self.raw, self.clean, strict=True):
            expected = Decimal(raw["Review Rating"]) if raw["Review Rating"] else medians[raw["Category"]]
            self.assertEqual(Decimal(clean["review_rating"]), expected)

    def test_features(self):
        days = {"Weekly": 7, "Fortnightly": 14, "Bi-Weekly": 14, "Monthly": 30,
                "Quarterly": 90, "Every 3 Months": 90, "Annually": 365}
        bands = {"Young Adult": (18, 31), "Adult": (32, 44),
                 "Middle-aged": (45, 57), "Senior": (58, 70)}
        segments = {"New": (0, 1), "Returning": (2, 10), "Loyal": (11, 50)}
        for row in self.clean:
            self.assertEqual(int(row["purchase_frequency_days"]), days[row["frequency_of_purchases"]])
            low, high = bands[row["age_group"]]
            self.assertTrue(low <= int(row["age"]) <= high)
            low, high = segments[row["customer_segment"]]
            self.assertTrue(low <= int(row["previous_purchases"]) <= high)
