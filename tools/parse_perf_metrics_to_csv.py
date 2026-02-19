import re
import csv
import argparse

START_MARK = "============ Serving Benchmark Result ============"
END_MARK = "=================================================="

kv_pattern = re.compile(r"^(.*?):\s+(.*)$")


def convert_value(v: str):
    v = v.strip()
    try:
        if "." in v:
            return float(v)
        return int(v)
    except ValueError:
        return v


def parse_log(log_path: str):
    records = []
    current = None
    in_block = False
    column_order = []

    with open(log_path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.rstrip()

            if START_MARK in line:
                current = {}
                in_block = True
                continue

            if END_MARK in line and in_block:
                records.append(current)
                current = None
                in_block = False
                continue

            if not in_block or not line:
                continue

            m = kv_pattern.match(line)
            if m:
                key = m.group(1).strip()
                value = convert_value(m.group(2))

                if key not in column_order:
                    column_order.append(key)

                current[key] = value

    return records, column_order


def write_csv(records, column_order, output_csv):
    with open(output_csv, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=column_order)
        writer.writeheader()
        for r in records:
            writer.writerow(r)


def main():
    parser = argparse.ArgumentParser(description="Parse benchmark log to CSV (preserve log order)")
    parser.add_argument("--input", "-i", required=True, help="input benchmark log file")
    parser.add_argument("--output", "-o", required=True, help="output csv file")
    args = parser.parse_args()

    records, order = parse_log(args.input)
    write_csv(records, order, args.output)

    print(f"Parsed {len(records)} benchmark records")
    print(f"CSV written to: {args.output}")
    print("Column order preserved according to log appearance.")


if __name__ == "__main__":
    main()

