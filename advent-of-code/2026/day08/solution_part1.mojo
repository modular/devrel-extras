from std.itertools import count, take_while, drop, take
from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location


def parse_input[
    origin: ImmOrigin
](input: StringSpan[origin]) raises -> Tuple[StringSpan[origin], Int, Int]:
    var lines = input.splitlines()
    return (
        lines[0].removeprefix("Seed: "),
        Int(lines[1].removeprefix("Password start: ")),
        Int(lines[2].removeprefix("Password length: ")),
    )


def decode_password(seed: StringSpan, start: Int, length: Int) raises -> String:
    var first = start - 1
    var extended_seed = List(seed.bytes())

    def too_short(step: Int) {imm} -> Bool:
        return len(extended_seed) < first + length

    for i in take_while(count(start=1), too_short):
        # Append the `i` extended_seed starting at the `i`th letter, reversed.
        var chunk = [byte for byte in take(drop(extended_seed, i - 1), i)]
        chunk.reverse()
        extended_seed.extend(chunk^)

    return String(from_utf8=extended_seed[first : first + length])


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()

    var seed, start, length = parse_input(input)
    print(t"password: {decode_password(seed, start, length)}")
