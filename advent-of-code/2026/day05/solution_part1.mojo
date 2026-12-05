from std.collections import Set
from std.os.path import dirname
from std.pathlib import Path
from std.reflection import source_location


__union Button[origin: ImmOrigin](ImplicitlyCopyable):
    case append(StringSpan[Self.origin])
    case multiply(Int)
    case divide(Int)
    case replace(StringSpan[Self.origin], StringSpan[Self.origin])
    case octal()
    case backspace()

    @staticmethod
    def parse(label: StringSpan[Self.origin]) raises -> Self:
        """Parses a button label with its brackets removed, such as `*9`."""
        match label.split("->"):
            case [old, new]:
                # This rebind is unfortunate...
                # (https://github.com/modular/modular/issues/7908)
                return .replace(
                    rebind[StringSpan[Self.origin]](old),
                    rebind[StringSpan[Self.origin]](new),
                )
            case ["oct"]:
                return .octal()
            case ["bksp"]:
                return .backspace()
            case _:
                pass

        # The remaining buttons are told apart by their first character.
        match label[byte=:1], label[byte=1:]:
            case "*", factor:
                return .multiply(Int(factor))
            case "/", divisor:
                return .divide(Int(divisor))
            case _:
                return .append(label)

    def press(self, display: Int) raises -> Int:
        match self:
            case .append(digits):
                return Int(String(t"{display}{digits}"))
            case .multiply(factor):
                return display * factor
            case .divide(divisor):
                return display // divisor
            case .replace(old, new):
                return Int(String(display).replace(old, new))
            case .octal():
                return Int(oct(display, prefix=""))
            case .backspace():
                return display // 10


def reachable(buttons: ImmSpan[Button[_], _], presses: Int) raises -> Set[Int]:
    var displays: Set[Int] = {0}
    for _ in range(presses):
        # Reachable in at most n + 1 presses means reachable in at most n
        # presses, or one press away from a display that is.
        displays |= {
            button.press(display) for display in displays for button in buttons
        }
    return displays^


def main() raises:
    var here = Path(dirname(source_location().file_name()))
    var document = open(here / "input.txt", mode="r").read()

    var buttons = [
        Button.parse(token.removeprefix("[").removesuffix("]"))
        for token in document.split()
    ]
    var total = iter(reachable(buttons, presses=3)).fold(
        0, lambda (total: Int, display: Int) -> Int: total + display
    )
    print(t"sum of reachable numbers: {total}")
