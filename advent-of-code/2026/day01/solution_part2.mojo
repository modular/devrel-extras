from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location


def day_one_solution(
    comparator: Some[def(Int, Int) -> Bool],
) raises -> Int:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()

    # Count how often each ID appears.
    var occurrences = Dict[Int, Int]()
    for line in input.splitlines():
        var id = Int(line)
        occurrences.setdefault(id, 0) += 1

    # Collect the IDs, then sort them based on the comparator.
    var ids = List[Int](occurrences.keys())

    def sort_ids_by_occurences(a: Int, b: Int) {ref} -> Bool:
        return comparator(occurrences.get(a, 0), occurrences.get(b, 0))

    sort(ids, sort_ids_by_occurences)

    return ids[0] * ids[1] * ids[2]


def part_one() raises -> Int:
    return day_one_solution(Int.__gt__)


def part_two() raises -> Int:
    return day_one_solution(Int.__lt__)


def main() raises:
    print(t"Part1: {part_one()}")
    print(t"Part2: {part_two()}")
