from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location
from std.iter import chain, once


# The robot passes the waypoints in this order, over and over.
comptime color_cycle: StaticString = "oygbvr"
comptime num_colors = len(color_cycle.codepoints())
comptime red = color_cycle.find("r").or_else(-1)


def robot_move_distance(from_color: Int, to_color: Int) -> Int:
    """How far the robot moves from one color to the next waypoint of another.

    Moving to the same color takes a full lap.
    """
    return (to_color - from_color - 1) % num_colors + 1


def longest_distance(program: StringSpan) -> Int:
    # Map each instruction into its byte index (o=0 ... r=5).
    var color_indices = List(
        map(
            program.codepoint_slices(),
            lambda (color: type_of(program)) -> Int: color_cycle.find(
                color
            ).or_else(-1),
        )
    )

    # Starting at 'r', the longest move is to another 'r'.
    # Once 'r' runs out, the next longest is 'v' -> 'b' -> ... -> 'o'.
    # Sort the colors from red down to orange.
    sort(color_indices, Int.__gt__)

    def robot_move_distance(from_color: Int, to_color: Int) -> Int:
        return (to_color - from_color - 1) % num_colors + 1

    var distance = 0
    var moves = zip(chain(once(red), color_indices), color_indices)
    for from_color, to_color in moves^:
        distance += robot_move_distance(from_color, to_color)
    return distance


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()
    print(t"Longest distance: {longest_distance(input)}")
