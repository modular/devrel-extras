from std.collections import Set
from std.itertools import product
from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location

comptime Position = SIMD[.int, 2]


enum Tile:
    case path
    case crystal
    case robot
    case shelter

    @staticmethod
    def parse(tile: StringSpan) raises -> Self:
        match tile:
            case ".":
                return .path
            case "#":
                return .crystal
            case "@":
                return .robot
            case "S":
                return .shelter
            case _:
                raise Error(t"unknown tile: {tile}")

    def is_open(self) -> Bool:
        match self:
            case .crystal:
                return False
            case .path | .robot | .shelter:
                return True


enum Direction:
    case up
    case down
    case left
    case right

    def offset(self) -> Position:
        match self:
            case .up:
                return [-1, 0]
            case .down:
                return [1, 0]
            case .left:
                return [0, -1]
            case .right:
                return [0, 1]


@fieldwise_init
struct Region:
    var tiles: List[List[Tile]]

    @staticmethod
    def parse(sketch: StringSpan) raises -> Self:
        return Self(
            [
                [Tile.parse(tile) for tile in line.codepoint_slices()]
                for line in sketch.splitlines()
            ]
        )

    def __getitem__(self, position: Position) -> Tile:
        return self.tiles[position[0]][position[1]]

    def find(self, tile: Tile) -> List[Position]:
        var rows = range(len(self.tiles))
        var columns = range(len(self.tiles[0]))
        return [
            Position(row, column)
            for row, column in product(rows, columns)
            if self.tiles[row][column] == tile
        ]

    def steps_from(self, start: Position) -> Dict[Position, Int]:
        """The fewest steps from `start` to each tile a robot can reach."""
        var steps: Dict[Position, Int] = {start: 0}

        # BFS
        var newest: List = [start]
        var instructions = 0
        while newest:
            instructions += 1
            var reached = List[Position]()
            for position in newest:
                for direction in [
                    Direction.up,
                    Direction.down,
                    Direction.left,
                    Direction.right,
                ]:
                    # Crystals border every region, so this stays on the map.
                    var neighbor = position + direction.offset()
                    if self[neighbor].is_open() and neighbor not in steps:
                        steps[neighbor] = instructions
                        reached.append(neighbor)
            newest = reached^
        return steps^


def cheapest(
    steps: ImmSpan[Dict[Position, Int], _], free: Set[Position]
) -> Optional[Int]:
    """The fewest steps to move each robot into its own shelter from `free`."""
    if not steps:
        return 0

    # Try each shelter the first robot can reach, then place the others.
    var fewest: Optional[Int] = None
    for shelter in free:
        if case .some(to_shelter) = steps[0].find(shelter):
            if case .some(rest) = cheapest(steps[1:], free - {shelter}):
                fewest = min(fewest.or_else(Int.max), to_shelter + rest)
    return fewest


def fewest_instructions(region: Region) raises -> Int:
    """The fewest instructions to move every robot into its own shelter."""
    var steps = [region.steps_from(robot) for robot in region.find(.robot)]
    var shelters = {shelter for shelter in region.find(.shelter)}
    guard case .some(fewest) = cheapest(steps, shelters) else:
        raise Error("the robots can't reach their shelter :(")
    return fewest


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()

    var regions = [Region.parse(sketch) for sketch in input.split("\n\n")]
    var answer = iter(regions^).fold(
        1, lambda (total, region) raises: total * fewest_instructions(region)
    )
    print(t"product of fewest instructions: {answer}")
