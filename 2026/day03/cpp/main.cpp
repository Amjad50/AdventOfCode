#include <cassert>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

using Board = std::vector<std::vector<bool>>;

long flat_box(const Board &board, int x, int y) {
    if (!board[y][x]) {
        return 0;
    }

    long boxes = 0;
    int size = 1;
    while (x + size < (int)board.size() && y + size < (int)board.size()) {
        if (board[y + size][x] && board[y][x + size] && board[y + size][x + size]) {
            boxes += 1;
        }
        size += 1;
    }
    return boxes;
}

long rotatable_box(const Board &board, int x, int y) {
    if (!board[y][x]) {
        return 0;
    }

    long boxes = 0;
    int size = 2;
    while (y + size < (int)board.size()) {
        for (int rot = 1; rot < size; rot++) {
            if (x - rot >= 0
                && x + size - rot < (int)board.size()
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

long part1(const Board &board) {
    long boxes = 0;
    for (int y = 0; y < (int)board.size(); y++) {
        for (int x = 0; x < (int)board[0].size(); x++) {
            boxes += flat_box(board, x, y);
        }
    }
    return boxes;
}

long part2(const Board &board) {
    long boxes = 0;
    for (int y = 0; y < (int)board.size(); y++) {
        for (int x = 0; x < (int)board[0].size(); x++) {
            boxes += flat_box(board, x, y) + rotatable_box(board, x, y);
        }
    }
    return boxes;
}

int main(int argc, char **argv) {
    if (argc < 2) {
        std::cerr << "usage: " << argv[0] << " <input file>\n";
        return 1;
    }
    std::ifstream f(argv[1]);
    std::stringstream ss;
    ss << f.rdbuf();
    std::string inp = ss.str();

    Board board;
    std::istringstream lines(inp);
    for (std::string line; std::getline(lines, line);) {
        if (line.empty()) continue;
        std::vector<bool> row;
        for (char c : line) row.push_back(c == '#');
        board.push_back(row);
    }
    assert(!board.empty() && board.size() == board[0].size());

    std::cout << "Part 1: " << part1(board) << "\n";
    std::cout << "Part 2: " << part2(board) << "\n";
}
