var inp = File.ReadAllText(args[0]);
bool[][] board = inp
    .Split('\n', StringSplitOptions.RemoveEmptyEntries)
    .Select(line => line.Select(c => c == '#').ToArray())
    .ToArray();
if (!(board.Length > 0 && board.Length == board[0].Length)) throw new Exception("board must be square");

Console.WriteLine($"Part 1: {Part1(board)}");
Console.WriteLine($"Part 2: {Part2(board)}");

static long FlatBox(bool[][] board, int x, int y)
{
    if (!board[y][x])
    {
        return 0;
    }

    long boxes = 0;
    int size = 1;
    while (x + size < board.Length && y + size < board.Length)
    {
        if (board[y + size][x] && board[y][x + size] && board[y + size][x + size])
        {
            boxes += 1;
        }
        size += 1;
    }
    return boxes;
}

static long RotatableBox(bool[][] board, int x, int y)
{
    if (!board[y][x])
    {
        return 0;
    }

    long boxes = 0;
    int size = 2;
    while (y + size < board.Length)
    {
        for (int rot = 1; rot < size; rot++)
        {
            if (x - rot >= 0
                && x + size - rot < board.Length
                && board[y + size - rot][x - rot]
                && board[y + rot][x + size - rot]
                && board[y + size][x + size - 2 * rot])
            {
                boxes += 1;
            }
        }
        size += 1;
    }
    return boxes;
}

static long Part1(bool[][] board)
{
    long boxes = 0;
    for (int y = 0; y < board.Length; y++)
    {
        for (int x = 0; x < board[0].Length; x++)
        {
            boxes += FlatBox(board, x, y);
        }
    }
    return boxes;
}

static long Part2(bool[][] board)
{
    long boxes = 0;
    for (int y = 0; y < board.Length; y++)
    {
        for (int x = 0; x < board[0].Length; x++)
        {
            boxes += FlatBox(board, x, y) + RotatableBox(board, x, y);
        }
    }
    return boxes;
}
