from std.math import sqrt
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


def letter_at(seed: StringSpan, var index: Int) -> Byte:
    # The extended seed is far too long to build (likein part 1).
    # However, every appended letter is a copy of an earlier one.
    # So we can follow the copies back until `index` lands in the original seed.
    var seed_bytes = seed.as_bytes()
    while index >= len(seed_bytes):
        # Step `n` appends `n` letters, so after `n` steps the seed has grown
        # by (1 + 2 + ... + n).
        # We can find the step `n` that appended `index`, and where in that
        # step's chunk it is.
        var appended = index - len(seed_bytes)

        # We can use the quadratic formula to find the first `n` where
        # (1 + 2 + ... + n) goes past `appended`.
        var a = 1
        var b = 1
        var c = -2 * appended

        var completed_steps = (-b + sqrt(b**2 - 4 * a * c)) // (2 * a)
        var n = completed_steps + 1
        var offset_in_chunk = appended - (n - 1) * n // 2

        # The chunk is the `n` letters starting at the `n`th letter, reversed.
        index = 2 * n - 2 - offset_in_chunk

    return seed_bytes[index]


def decode_password(seed: StringSpan, start: Int, length: Int) raises -> String:
    var first = start - 1
    var password = [letter_at(seed, i) for i in range(first, first + length)]
    return String(from_utf8=password)


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()

    var seed, start, length = parse_input(input)
    comptime start_offset = 100_000_000_000_000
    print(t"password: {decode_password(seed, start + start_offset, length)}")
