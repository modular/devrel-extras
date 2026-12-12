from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location


union Operation(ImplicitlyCopyable):
    # acc = acc + X
    case add(Int)
    # acc = X - acc
    case sub(Int)

    def apply(self, acc: Int) -> Int:
        match self:
            case .add(x):
                return acc + x
            case .sub(x):
                return x - acc


union Condition(ImplicitlyCopyable):
    # No condition, so the instruction always runs.
    case always()
    # if acc < Y
    case less_than(Int)
    # if acc > Y
    case greater_than(Int)

    @staticmethod
    def parse(words: ImmSpan[StringSpan[_], _]) raises -> Self:
        match words:
            case []:
                return .always()
            case ["if", "acc", "<", limit]:
                return .less_than(Int(limit))
            case ["if", "acc", ">", limit]:
                return .greater_than(Int(limit))
            case _:
                raise Error(t"unknown condition: {' '.join(words)}")

    def holds(self, acc: Int) -> Bool:
        match self:
            case .always():
                return True
            case .less_than(limit):
                return acc < limit
            case .greater_than(limit):
                return acc > limit


@fieldwise_init
struct Instruction(ImplicitlyCopyable):
    var operation: Operation
    var condition: Condition

    @staticmethod
    def parse(line: StringSpan) raises -> Self:
        match line.removeprefix("acc = ").split():
            case ["acc", "+", x, *condition]:
                return Self(.add(Int(x)), Condition.parse(condition))
            case [x, "-", "acc", *condition]:
                return Self(.sub(Int(x)), Condition.parse(condition))
            case _:
                raise Error(t"unknown instruction: {line}")

    def run(self, acc: Int) -> Int:
        if self.condition.holds(acc):
            return self.operation.apply(acc)
        return acc


def locate(program: ImmSpan[Instruction, _]) -> Int:
    # The item number of the official North Pole hard copy of pi.
    comptime pi_item = 2026
    return iter(program).fold(
        pi_item, lambda acc, instruction: instruction.run(acc)
    )


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var input = open(here / "input.txt", mode="r").read()

    var program = [Instruction.parse(line) for line in input.splitlines()]
    print(t"location of pi: {locate(program)}")
