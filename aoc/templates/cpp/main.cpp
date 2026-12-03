#include <fstream>
#include <iostream>
#include <sstream>
#include <string>

long part1(const std::string &inp) {
    return 0;
}

long part2(const std::string &inp) {
    return 0;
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
    std::cout << "Part 1: " << part1(inp) << "\n";
    std::cout << "Part 2: " << part2(inp) << "\n";
}
