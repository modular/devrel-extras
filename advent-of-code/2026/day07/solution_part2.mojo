from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location

comptime Coordinate = SIMD[.int, 2]


def find_x(input: StringSpan) raises -> Coordinate:
    raise Error("Still working on this...")


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()

    print(t"X coordinates: {find_x(input)}")
