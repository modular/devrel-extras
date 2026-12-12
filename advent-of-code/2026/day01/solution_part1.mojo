from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()

    # Count how often each ID appears.
    var occurrences = Dict[Int, Int]()
    for line in input.splitlines():
        var id = Int(line)
        occurrences.setdefault(id, 0) += 1

    # Collect the IDs, then sort them from most to least common.
    var ids = List[Int](occurrences.keys())
    sort(ids, lambda a, b: occurrences.get(a, 0) > occurrences.get(b, 0))

    var answer = ids[0] * ids[1] * ids[2]
    print(t"Part1: {answer}")
