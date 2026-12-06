from std.collections import Set
from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location


def parse_line(line: StringSpan) raises -> Tuple[Int, List[Int]]:
    var [id, connections] = line.split("-")
    return (Int(id), [Int(connection) for connection in connections.split(",")])


def read_wiring(manual: StringSpan) raises -> Dict[Int, List[Int]]:
    """Maps each light to the lights it's wired to."""
    var neighbors = Dict[Int, List[Int]]()
    for line in manual.splitlines():
        var id, connections = parse_line(line)
        for neighbor in connections:
            neighbors.get_or_insert(id, []).append(neighbor)
            neighbors.get_or_insert(neighbor, []).append(id)
    return neighbors^


def find_middle(neighbors: Dict[Int, List[Int]]) raises -> Int:
    # The corners are the only lights with two neighbors. Flooding inward
    # from all four at once the middle is the last one the flood reaches.
    var queue = [
        light
        for light, adjacent in zip(neighbors.keys(), neighbors.values())
        if len(adjacent) == 2
    ]
    var reached = Set(queue)
    var next = 0
    while next < len(queue):
        for neighbor in neighbors[queue[next]]:
            if not reached.insert(neighbor):
                queue.append(neighbor)
        next += 1
    return queue[len(queue) - 1]


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var manual = open(here / "input.txt", mode="r").read()

    print(t"middle light: {find_middle(read_wiring(manual))}")
