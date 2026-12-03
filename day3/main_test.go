package day3

import (
	"os"
	"strings"
	"testing"
)

type testCase struct {
	name  string
	input string
	want  int
}

func TestSquareCount(t *testing.T) {
	tests := []testCase{
		{"example 1", `
#...#
.....
.....
.....
#...#
`, 1},
		{"example 2", `
.#..#
.....
.....
.#..#
.....
`, 1},
		{"example 3", `
.....
.....
.##..
.##..
.....
`, 1},
		{"example 4", `
#.###
.##.#
##.##
.#.#.
.##.#
`, 1},
		{"example 5", `
#..#
.##.
.##.
#..#
`, 2},
		{"example 6", `
#...#
.....
..#.#
.....
#.#.#
`, 2},
		{"example 7", `
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
`, 2},
		{"example 8", `
.##..
.##.#
.....
#.##.
..##.
`, 2},
		{"example 9", `
#.#.#
.....
#.#.#
.....
#.#.#
`, 5},
		{"example 10", `
#####
#####
#####
#####
#####
`, 30},
		{"input", readInput(t), 279},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			forest := NewForest(strings.TrimSpace(tt.input))
			if got := forest.SquareCount(); got != tt.want {
				t.Errorf("SquareCount() = %d, want %d", got, tt.want)
			}
		})
	}
}

func TestRotatedSquareCount(t *testing.T) {
	tests := []testCase{
		{"example 1", `
#...#
.....
.....
.....
#...#
`, 1},
		{"example 2", `
.#...
....#
.....
#....
...#.
`, 1},
		{"example 3", `
..#..
.....
#...#
.....
..#..
`, 1},
		{"example 4", `
....#..
.......
#......
.......
......#
.......
..#....
`, 1},
		{"example 5", `
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
`, 6},
		{"example 6", `
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
`, 6},
		{"example 7", `
#.###
.##.#
##.##
.#.#.
.##.#
`, 5},
		{"example 8", `
#######
#######
#######
#######
#######
#######
#######
`, 196},
		{"input", readInput(t), 1110},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			forest := NewForest(strings.TrimSpace(tt.input))
			if got := forest.RotatedSquareCount(); got != tt.want {
				t.Errorf("RotatedSquareCount() = %d, want %d", got, tt.want)
			}
		})
	}
}

func TestSquareAtOffset(t *testing.T) {
	example := `
....#..
.......
#......
.......
......#
.......
..#....
`
	forest := NewForest(strings.TrimSpace(example))

	if !forest.IsSquare(4, 0, 2, 4) {
		t.Error("IsSquare(4, 0, 2, 4) = false, want true")
	}
	if forest.IsSquare(4, 0, 2, 3) {
		t.Error("IsSquare(4, 0, 2, 3) = true, want false")
	}
	if got := forest.SquareCountStartingAt(4, 0, true); got != 1 {
		t.Errorf("SquareCountStartingAt(4, 0, true) = %d, want 1", got)
	}
}

func readInput(t *testing.T) string {
	t.Helper()

	data, err := os.ReadFile("input")
	if err != nil {
		t.Fatalf("could not read input: %v", err)
	}
	return string(data)
}
