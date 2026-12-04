#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    bool **cells;
    int len;
} Board;

static long flat_box(Board board, int x, int y) {
    if (!board.cells[y][x]) {
        return 0;
    }

    long boxes = 0;
    int size = 1;
    while (x + size < board.len && y + size < board.len) {
        if (board.cells[y + size][x] && board.cells[y][x + size] && board.cells[y + size][x + size]) {
            boxes += 1;
        }
        size += 1;
    }
    return boxes;
}

static long rotatable_box(Board board, int x, int y) {
    if (!board.cells[y][x]) {
        return 0;
    }

    long boxes = 0;
    int size = 2;
    while (y + size < board.len) {
        for (int rot = 1; rot < size; rot++) {
            if (x - rot >= 0
                && x + size - rot < board.len
                && board.cells[y + size - rot][x - rot]
                && board.cells[y + rot][x + size - rot]
                && board.cells[y + size][x + size - 2 * rot]) {
                boxes += 1;
            }
        }
        size += 1;
    }
    return boxes;
}

static long part1(Board board) {
    long boxes = 0;
    for (int y = 0; y < board.len; y++) {
        for (int x = 0; x < board.len; x++) {
            boxes += flat_box(board, x, y);
        }
    }
    return boxes;
}

static long part2(Board board) {
    long boxes = 0;
    for (int y = 0; y < board.len; y++) {
        for (int x = 0; x < board.len; x++) {
            boxes += flat_box(board, x, y) + rotatable_box(board, x, y);
        }
    }
    return boxes;
}

static char *read_file(const char *path) {
    FILE *f = fopen(path, "rb");
    if (!f) {
        perror(path);
        exit(1);
    }
    fseek(f, 0, SEEK_END);
    long n = ftell(f);
    rewind(f);
    char *buf = malloc(n + 1);
    fread(buf, 1, n, f);
    buf[n] = '\0';
    fclose(f);
    return buf;
}

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "usage: %s <input file>\n", argv[0]);
        return 1;
    }
    char *inp = read_file(argv[1]);

    Board board = {0};
    int cols = 0;
    for (char *line = strtok(inp, "\n"); line; line = strtok(NULL, "\n")) {
        cols = strlen(line);
        board.cells = realloc(board.cells, (board.len + 1) * sizeof *board.cells);
        board.cells[board.len] = malloc(cols * sizeof **board.cells);
        for (int x = 0; x < cols; x++) {
            board.cells[board.len][x] = line[x] == '#';
        }
        board.len++;
    }
    assert(board.len > 0 && board.len == cols);

    printf("Part 1: %ld\n", part1(board));
    printf("Part 2: %ld\n", part2(board));
    free(inp);
}
