#!/usr/bin/env python3
"""cal dengan libur nasional Indonesia: cal-id.py [tahun] | [bulan tahun]"""
import calendar
import os
import sys
import time
import urllib.request
from datetime import date, datetime
from pathlib import Path

URL = "https://calendar.google.com/calendar/ical/id.indonesian%23holiday%40group.v.calendar.google.com/public/basic.ics"
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "cal-id.ics"
BULAN = "Januari Februari Maret April Mei Juni Juli Agustus September Oktober November Desember".split()
TTY = sys.stdout.isatty()


def color(code, text):
    return f"\033[{code}m{text}\033[0m" if TTY else text


def load():
    if not CACHE.exists() or time.time() - CACHE.stat().st_mtime > 30 * 86400:
        try:
            data = urllib.request.urlopen(URL, timeout=20).read()
            if b"END:VCALENDAR" not in data:
                raise ValueError("respons bukan kalender utuh")
            CACHE.parent.mkdir(parents=True, exist_ok=True)
            tmp = CACHE.with_suffix(".tmp")
            tmp.write_bytes(data)
            tmp.replace(CACHE)
        except (OSError, ValueError) as e:
            print(f"cal: gagal update data libur: {e}", file=sys.stderr)
    return CACHE.read_text(encoding="utf-8") if CACHE.exists() else ""


def holidays(ics):
    """{date: [nama]} untuk libur nasional & cuti bersama; hari perayaan biasa dilewati."""
    out = {}
    ics = ics.replace("\r\n", "\n").replace("\n ", "")  # unfold baris panjang
    for event in ics.split("BEGIN:VEVENT")[1:]:
        f = dict(line.split(":", 1) for line in event.splitlines() if ":" in line)
        if f.get("DESCRIPTION", "").startswith("Hari libur nasional"):
            day = datetime.strptime(f["DTSTART;VALUE=DATE"], "%Y%m%d").date()
            out.setdefault(day, []).append(f["SUMMARY"].replace("\\,", ","))
    return out


def month_lines(year, month, libur):
    lines = [f"{BULAN[month - 1]} {year}".center(20), "Sn Sl Rb Km Jm Sb " + color(31, "Mg")]
    weeks = calendar.monthcalendar(year, month)
    for week in weeks + [[0] * 7] * (6 - len(weeks)):
        cells = []
        for weekday, d in enumerate(week):
            cell = f"{d:2}" if d else "  "
            if d:
                day = date(year, month, d)
                codes = ["31"] if weekday == 6 or day in libur else []
                if day == date.today():
                    codes.append("7")
                if codes:
                    cell = color(";".join(codes), cell)
            cells.append(cell)
        lines.append(" ".join(cells))
    return lines


def main(args):
    nums = [int(a) for a in args]
    year = nums[-1] if nums else date.today().year
    months = nums[:1] if len(nums) == 2 else range(1, 13)
    if not (1 <= year <= 9999 and all(1 <= m <= 12 for m in months)):
        raise ValueError
    libur = holidays(load())

    blocks = [month_lines(year, m, libur) for m in months]
    for i in range(0, len(blocks), 3):
        for row in zip(*blocks[i:i + 3]):
            print("   ".join(row))

    shown = sorted(d for d in libur if d.year == year and d.month in months)
    for d in shown:
        print(color(31, f"{d.day:2} {BULAN[d.month - 1][:3]}"), ", ".join(libur[d]))
    if not any(d.year == year for d in libur):
        print(f"cal: tidak ada data libur untuk {year}", file=sys.stderr)


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except ValueError:
        sys.exit("pakai: cal [tahun] | cal [bulan tahun]")
