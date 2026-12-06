from std.collections import Set
from std.itertools import product
from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location

comptime Point = SIMD[DType.int, 2]


def parse_line(line: StringSpan) raises -> Tuple[Int, List[Int]]:
    var [id, connections] = line.split("-")
    return (Int(id), [Int(connection) for connection in connections.split(",")])


def read_wiring(manual: StringSpan) raises -> Dict[Int, List[Int]]:
    """Maps each light to the lights it's wired to."""
    # Connections aren't directional, and each one is listed only once, so
    # record it from both ends.
    var neighbors = Dict[Int, List[Int]]()
    for line in manual.splitlines():
        var id, connections = parse_line(line)
        for neighbor in connections:
            neighbors.get_or_insert(id, []).append(neighbor)
            neighbors.get_or_insert(neighbor, []).append(id)
    return neighbors^


def untangle(neighbors: Dict[Int, List[Int]]) raises -> List[List[Int]]:
    """Lays the lights out in rows, as they sit in the grid."""
    # Start at a corner and move to either neighbor.
    var corner = [
        light
        for light, adjacent in zip(neighbors.keys(), neighbors.values())
        if len(adjacent) == 2
    ][0]
    var [light, _] = neighbors[corner]
    var top_row: List[Int] = [corner, light]

    # Follow the edge to the next corner.
    while len(neighbors[light]) == 3:
        light = [
            neighbor
            for neighbor in neighbors[light]
            if neighbor not in top_row and len(neighbors[neighbor]) < 4
        ][0]
        top_row.append(light)

    # Once a row is placed, each of the lights in that row can now find their
    # remaining neighbor (e.g. the light below the top row).
    var placed = Set(top_row)
    var rows: List[List[Int]] = [top_row^]
    while True:
        var below = [
            neighbor
            for above in rows[len(rows) - 1]
            for neighbor in neighbors[above]
            if neighbor not in placed
        ]
        if not below:
            return rows^
        placed |= Set(below)
        rows.append(below^)


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var manual = open(here / "input.txt", mode="r").read()

    var position = Dict[Int, Point]()
    for y, row in enumerate(untangle(read_wiring(manual))):
        for x, light in enumerate(row):
            position[light] = Point(x, y)

    # How far across and down lights 2, 3 and 2026 are from light 1, in our
    # layout.
    var from_1_to_2 = position[2] - position[1]
    var from_1_to_3 = position[3] - position[1]
    var from_1_to_2026 = position[2026] - position[1]

    # Where the setup method puts lights 1, 2 and 3.
    comptime coord_light1 = Point(47, 30)
    comptime coord_light2 = Point(29, 59)
    comptime coord_light3 = Point(56, 35)

    # NOTE: I'm sure there's a fancier/faster way to do the below with
    # something like cross-products, but this approach is simpler to understand.

    # On the real grid one step right/down in our layout becomes a step in
    # _some_ direction. Try the combinations, and keep the one that puts lights
    # 2 and 3 where they belong.
    var directions = ImmSpan(
        [Point(1, 0), Point(0, 1), Point(-1, 0), Point(0, -1)]
    )
    for right, down in product(directions, directions):

        def place(steps: Point) {imm} -> Point:
            return coord_light1 + steps[0] * right + steps[1] * down

        if (
            place(from_1_to_2) == coord_light2
            and place(from_1_to_3) == coord_light3
        ):
            print(t"light 2026: {place(from_1_to_2026)}")
            return
