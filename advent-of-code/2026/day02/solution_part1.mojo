from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location
from std.itertools import cycle


def total_distance(instructions: StringSpan) raises -> Int:
    var waypoints = cycle("oygbvr".codepoint_slices())

    var distance = 0
    for instruction in instructions:
        while True:
            distance += 1
            if instruction == next(waypoints):
                break

    return distance


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var instructions = open(here / "input.txt", mode="r").read()
    print(t"total distance: {total_distance(instructions)}")
