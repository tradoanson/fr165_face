import re
import unittest
from datetime import date
from pathlib import Path

ROWS = [tuple(map(int, m)) for m in re.findall(r'\[(\d+),(\d+),(\d+)\]', (Path(__file__).resolve().parents[1] / 'source/Lunar.mc').read_text())]
EPOCH = date(1970, 1, 1)

def lunar(d):
    day = (date.fromisoformat(d) - EPOCH).days
    if not ROWS[0][0] <= day < ROWS[-1][0]:
        return None
    start, month, leap = next(r for r in reversed(ROWS) if r[0] <= day)
    return day - start + 1, month, leap

class LunarTests(unittest.TestCase):
    def test_month_lengths(self):
        for a, b in zip(ROWS, ROWS[1:]):
            self.assertIn(b[0] - a[0], (29, 30))

    def test_tet(self):
        self.assertEqual(lunar('2025-01-29'), (1, 1, 0))
        self.assertEqual(lunar('2026-02-17'), (1, 1, 0))

    def test_leap_month(self):
        self.assertEqual(lunar('2025-07-25'), (1, 6, 1))

    def test_outside_table(self):
        self.assertIsNone(lunar('2041-01-01'))

if __name__ == '__main__':
    unittest.main()
