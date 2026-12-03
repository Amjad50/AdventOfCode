#include <stdio.h>
#include <stdlib.h>

static long part1(const char *inp) {
    return 0;
}

static long part2(const char *inp) {
    return 0;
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
    printf("Part 1: %ld\n", part1(inp));
    printf("Part 2: %ld\n", part2(inp));
    free(inp);
}
