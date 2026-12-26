# csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
# may be quoted, "" a quote inside) read by the csv module, and per city:
# rows, the sum of the amounts (in cents), the sum of the quantities and
# the largest amount; the cities in byte order.
import csv


def main():
    cities = {}
    rows = 0
    try:
        f = open("input.csv", newline="")
    except OSError:
        print("no input.csv")
        raise SystemExit(1)
    with f:
        reader = csv.reader(f)
        next(reader)
        for rec in reader:
            rows += 1
            cents = int(rec[3].replace(".", ""))
            qty = int(rec[4])
            c = cities.get(rec[2])
            if c is None:
                c = cities[rec[2]] = [0, 0, 0, 0]
            c[0] += 1
            c[1] += cents
            c[2] += qty
            if cents > c[3]:
                c[3] = cents
    print(f"rows {rows}")
    for name in sorted(cities):
        print(name, *cities[name])


main()
