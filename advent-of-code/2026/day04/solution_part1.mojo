from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location

comptime unknown = Byte(ord("?"))


def can_print(barcode: StringSpan, instruction_count: Int) -> Bool:
    var printed = List[Byte](length=instruction_count, fill=unknown)

    for i, color in filter(
        enumerate(barcode.bytes()),
        lambda (entry: Tuple[Int, Byte]) -> Bool: entry[1] != unknown,
    ):
        # Since the printer repeats its instructions, position i is printed by
        # instruction i % instruction_count.
        ref instruction = printed[i % instruction_count]

        # The instruction is not yet set, so we can set it to the current color.
        if instruction == unknown:
            instruction = color
        # The instruction already has a color, so this position's color must
        # match it otherwise this instruction count can't print the barcode.
        elif instruction != color:
            return False

    return True


def fewest_instructions(barcode: StringSpan) -> Int:
    var length = len(barcode.bytes())
    var printable_counts = filter(
        range(1, length),
        lambda (instruction_count: Int) -> Bool: can_print(
            barcode, instruction_count
        ),
    )
    # If no smaller count works, one instruction per position always does.
    return printable_counts^.nth(0).or_else(length)


def total_instructions(barcodes: StringSpan) -> Int:
    var lines = barcodes.splitlines()
    return map(
        lines,
        lambda (line: type_of(lines[0])) -> Int: fewest_instructions(line),
    ).fold(0, lambda (total: Int, count: Int) -> Int: total + count)


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var barcodes = open(here / "input.txt", mode="r").read()
    print(t"total instructions: {total_instructions(barcodes)}")
