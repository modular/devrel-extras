from std.bit import pop_count
from std.itertools import product
from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location

# Each tile is the set of directions it could still connect in, with one bit
# per direction.
comptime Directions = UInt8
comptime nowhere: Directions = 0b0000
comptime up: Directions = 0b0001
comptime right: Directions = 0b0010
comptime down: Directions = 0b0100
comptime left: Directions = 0b1000
comptime anywhere: Directions = up | right | down | left

comptime Position = Tuple[Int, Int]

comptime Board = List[List[Directions]]


# A trace connects in exactly two directions, so a tile is "complete" once two
# are left.
def is_complete(tile: Directions) -> Bool:
    return pop_count(tile) == 2


# A complete trace or an obstruction.
def is_settled(tile: Directions) -> Bool:
    return is_complete(tile) or tile == nowhere


def parse_tile(tile: StringSpan) raises -> Directions:
    match tile:
        case "#":
            return nowhere
        case ".":
            # A damaged trace could connect anywhere until it's ruled out.
            return anywhere
        case "|":
            return up | down
        case "-":
            return left | right
        case "F":
            return down | right
        case "7":
            return down | left
        case "L":
            return up | right
        case "J":
            return up | left
        case _:
            raise Error(t"unknown tile: {tile}")


def base_print_time(tile: Directions) -> Int:
    match tile:
        case == (up | down):
            return 2
        case == (left | right):
            return 3
        case == (down | right):
            return 5
        case == (down | left):
            return 7
        case == (up | right):
            return 11
        case == (up | left):
            return 13
        case _:
            return 0


def step(position: Position, direction: Directions) -> Position:
    var row, column = position
    match direction:
        case == up:
            return (row - 1, column)
        case == right:
            return (row, column + 1)
        case == down:
            return (row + 1, column)
        case == left:
            return (row, column - 1)
        case _:
            return position


def opposite(direction: Directions) -> Directions:
    match direction:
        case == up:
            return down
        case == right:
            return left
        case == down:
            return up
        case == left:
            return right
        case _:
            return nowhere


def parse_board(sketch: StringSpan) raises -> Board:
    return [
        [parse_tile(tile) for tile in line.codepoint_slices()]
        for line in sketch.splitlines()
    ]


def tile_at(board: Board, position: Position) -> Directions:
    var row, column = position
    if 0 <= row < len(board) and 0 <= column < len(board[0]):
        return board[row][column]
    return nowhere


def narrow(board: Board, position: Position) -> Directions:
    # Rule out the connections that the tile at `position` can't make

    var tile = tile_at(board, position)
    if is_settled(tile):
        return tile

    # Directions this tile _could_ connect in.
    var possible = nowhere
    # Directions this tile _must_ connect in.
    var certain = nowhere

    for outward in [up, right, down, left]:
        var inward = opposite(outward)
        var neighbor = tile_at(board, step(position, outward))
        if (tile & outward) != nowhere and (neighbor & inward) != nowhere:
            possible |= outward
            if is_complete(neighbor):
                certain |= outward

    if is_complete(certain):
        return certain

    # Keep only the possible connections.
    # Only two left means the tile is now complete.
    return possible


def deduce(mut board: Board):
    # Ruling out a connection can rule out connections next to it, so keep
    # going until a full pass over the board rules out nothing new.
    while True:
        var changed = False
        for row, column in product(range(len(board)), range(len(board[0]))):
            var narrowed = narrow(board, (row, column))
            if narrowed != board[row][column]:
                board[row][column] = narrowed
                changed = True
        if not changed:
            return


def total_print_time(board: Board) -> Int:
    def print_time_at(position: Position) {imm} -> Int:
        var row, column = position
        var position_factor = 1 + row + 1000 * column
        return base_print_time(tile_at(board, position)) * position_factor

    var positions = product(range(len(board)), range(len(board[0])))
    return map(positions, print_time_at).fold(0, Int.__add__)


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var sketch = open(here / "input.txt", mode="r").read()

    var board = parse_board(sketch)
    deduce(board)
    print(t"print time: {total_print_time(board)}")
