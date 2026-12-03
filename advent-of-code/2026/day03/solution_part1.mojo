from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location
from std.itertools import cycle
from std.collections import Set


def number_of_squares(forest: StringSpan) raises -> Int:
    # trees[y] holds the x of every tree in row y (top left is (0, 0)).
    var trees = Dict[Int, Set[Int]]()
    var squares = 0

    for y, row in enumerate(forest.splitlines()):
        # Trees seen so far in this row.
        var this_row = Set[Int]()

        for x, _ in filter(
            enumerate(row.codepoint_slices()),
            lambda (tile: Tuple[Int, type_of(row)]) -> Bool: tile[1] == "#",
        ):
            # Assume this tree is the bottom right. Each tree to its left in
            # this row is a bottom left, which fixes the side length.
            for left_x in this_row:
                var side_length = x - left_x
                var top_y = y - side_length
                if top_y < 0:
                    continue

                ref top_row = trees[top_y]
                if left_x in top_row and x in top_row:
                    squares += 1

            this_row.add(x)

        trees[y] = this_row^

    return squares


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var forest = open(here / "input.txt", mode="r").read()
    print(t"number of squares: {number_of_squares(forest)}")
