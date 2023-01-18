import csv
import sys

with sys.stdin as csvin:
    reader = csv.reader(csvin, delimiter=',')
    for row in reader:
        if row[0] == "id":
            continue
        row_id = row[0]
        if len(row_id) == 4:
            print(f"{row_id}|00{row_id[0]}/{row_id[1:]}")
        else:
            print(f"{row_id}|000/{row_id}")


