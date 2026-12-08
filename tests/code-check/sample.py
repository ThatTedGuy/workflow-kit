"""Sample Python file for the code check tests."""


def load_items(path):
    """Read the items.

    The docstring lines don't count.
    """
    items = []
    with open(path) as f:
        for line in f:
            items.append(line.strip())
    text = "# not a comment"
    return items + [text]


class Store:
    def short(self):
        return 1


def wrapped_signature(
    first,
    second,
) -> list:
    total = first + second
    doubled = total * 2
    halved = total / 2
    summed = doubled + halved
    return [summed]
