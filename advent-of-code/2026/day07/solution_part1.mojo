from std.collections import Set
from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location

comptime Coordinate = SIMD[.int, 2]


__union Instruction(Copyable, Writable):
    case is_at(Coordinate)
    case is_from(Coordinate, String)
    case is_between(String, String)


def parse_line(line: String) raises -> Tuple[String, Instruction]:
    match line.split(" "):
        case [name, "is", "at", coord]:
            var [x, y] = coord.split(",")
            return (String(name), .is_at([Int(x), Int(y)]))
        case [name, "is", "between", first, "and", second]:
            return (String(name), .is_between(String(first), String(second)))
        case [name, "is", coord, "from", other]:
            var [x, y] = coord.split(",")
            return (String(name), .is_from([Int(x), Int(y)], String(other)))
        case _:
            pass

    raise Error(t"unknown instruction: {line}")


def coordinate_of(
    name: String,
    instructions: Dict[String, Instruction],
    mut cache: Dict[String, Coordinate],
) raises -> Coordinate:
    # Results are cached, so a name that several instructions refer to is only
    # looked for once (memoization).
    if case .some(coord) = cache.find(name):
        return coord

    # Find the coord of `name` by recursing into the names its instruction
    # refers to, until recursion ends at an `.is_at` line with a fixed
    # coordinate.
    var coord: Coordinate
    match instructions[name]:
        case .is_at(fixed):
            coord = fixed
        case .is_between(first, second):
            var a = coordinate_of(first, instructions, cache)
            var b = coordinate_of(second, instructions, cache)
            coord = (a + b) // 2
        case .is_from(offset, target):
            var target_coord = coordinate_of(target, instructions, cache)
            coord = target_coord + offset

    cache[name] = coord
    return coord


def find_shovel(input: StringSpan) raises -> Coordinate:
    var instructions = Dict[String, Instruction]()
    for line in input.splitlines():
        var name, instruction = parse_line(String(line))
        instructions[name] = instruction^

    var cache = Dict[String, Coordinate]()
    return coordinate_of("SHOVEL", instructions, cache)


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()

    print(t"shovel coordinates: {find_shovel(input)}")
