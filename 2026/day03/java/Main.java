import java.nio.file.Files;
import java.nio.file.Path;

public class Main {
    static long flatBox(boolean[][] board, int x, int y) {
        if (!board[y][x]) {
            return 0;
        }

        long boxes = 0;
        int size = 1;
        while (x + size < board.length && y + size < board.length) {
            if (board[y + size][x] && board[y][x + size] && board[y + size][x + size]) {
                boxes += 1;
            }
            size += 1;
        }
        return boxes;
    }

    static long rotatableBox(boolean[][] board, int x, int y) {
        if (!board[y][x]) {
            return 0;
        }

        long boxes = 0;
        int size = 2;
        while (y + size < board.length) {
            for (int rot = 1; rot < size; rot++) {
                if (x - rot >= 0
                        && x + size - rot < board.length
                        && board[y + size - rot][x - rot]
                        && board[y + rot][x + size - rot]
                        && board[y + size][x + size - 2 * rot]) {
                    boxes += 1;
                }
            }
            size += 1;
        }
        return boxes;
    }

    static long part1(boolean[][] board) {
        long boxes = 0;
        for (int y = 0; y < board.length; y++) {
            for (int x = 0; x < board[0].length; x++) {
                boxes += flatBox(board, x, y);
            }
        }
        return boxes;
    }

    static long part2(boolean[][] board) {
        long boxes = 0;
        for (int y = 0; y < board.length; y++) {
            for (int x = 0; x < board[0].length; x++) {
                boxes += flatBox(board, x, y) + rotatableBox(board, x, y);
            }
        }
        return boxes;
    }

    public static void main(String[] args) throws Exception {
        String inp = Files.readString(Path.of(args[0]));
        boolean[][] board = inp.lines()
                .filter(line -> !line.isEmpty())
                .map(line -> {
                    boolean[] row = new boolean[line.length()];
                    for (int x = 0; x < line.length(); x++) {
                        row[x] = line.charAt(x) == '#';
                    }
                    return row;
                })
                .toArray(boolean[][]::new);
        assert board.length > 0 && board.length == board[0].length;

        System.out.println("Part 1: " + part1(board));
        System.out.println("Part 2: " + part2(board));
    }
}
