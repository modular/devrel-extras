from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location
from std.collections import Set


def number_of_squares(forest: StringSpan) raises -> Int:
    # trees[y] holds the x of every tree in row y (top left is (0, 0)).
    var trees = Dict[Int, Set[Int]]()
    var squares = 0

    for y, row in enumerate(forest.splitlines()):
        trees[y] = {}

        for x, _ in filter(
            enumerate(row.codepoint_slices()),
            lambda (tile: Tuple[Int, type_of(row)]) -> Bool: tile[1] == "#",
        ):
            # Assume this tree is the last corner of the square.
            # We pair it with each earlier tree as a potential neighbouring
            # corner.
            for neighbour_y in range(y + 1):
                for neighbour_x in trees[neighbour_y]:
                    var dx = x - neighbour_x
                    var dy = y - neighbour_y

                    # The other two corners sit at an offset of (dy, -dx).
                    #
                    # We can skip this nieghbour if its not to the left, or if
                    # the resulting square would be outside of our forest grid.
                    if dx <= 0 or neighbour_y - dx < 0:
                        continue
                    if (
                        neighbour_x + dy in trees[neighbour_y - dx]
                        and x + dy in trees[y - dx]
                    ):
                        squares += 1

            trees[y].add(x)

    return squares


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var forest = open(here / "input.txt", mode="r").read()
    print(t"number of squares: {number_of_squares(forest)}")
