package day3

import (
	"fmt"
	"strings"
)

const tree = '#'

type Forest struct {
	matrix        [][]bool
	width, height int
}

func NewForest(input string) Forest {
	lines := strings.Split(strings.TrimSpace(input), "\n")

	height := len(lines)
	if height == 0 {
		panic("invalid input given to NewForest: blank")
	}

	width := len(lines[0])
	if width == 0 {
		panic("invalid input given to NewForest: first line blank")
	}

	m := make([][]bool, height)

	for y, line := range lines {
		if len(line) != width {
			panic(fmt.Sprintf("invalid input given to NewForest: the length of line %d is %d while the first line's length is %d", y+1, len(line), width))
		}
		row := make([]bool, width)
		for x, char := range line {
			if char == tree {
				row[x] = true
			}
		}
		m[y] = row
	}

	return Forest{matrix: m, width: width, height: height}
}

func (f Forest) SquareCount() int {
	return f.squareCount(false)
}

func (f Forest) RotatedSquareCount() int {
	return f.squareCount(true)
}

func (f Forest) squareCount(allowRotation bool) int {
	count := 0
	for x := 0; x < f.width; x++ {
		for y := 0; y < f.height; y++ {
			count += f.SquareCountStartingAt(x, y, allowRotation)
		}
	}
	return count
}

func (f Forest) IsSquare(x, y, xDist, yDist int) bool {
	x += xDist
	y += yDist
	if !f.TreeAt(x, y) {
		return false
	}

	x -= yDist
	y += xDist
	if !f.TreeAt(x, y) {
		return false
	}

	x -= xDist
	y -= yDist
	if !f.TreeAt(x, y) {
		return false
	}

	return true
}

func (f Forest) SquareCountStartingAt(x, y int, allowRotation bool) int {
	if !f.TreeAt(x, y) {
		return 0
	}

	count := 0
	for x2 := x + 1; x2 < f.width; x2++ {
		xDist := x2 - x

		yRange := 0
		if allowRotation {
			yRange = x
		}

		for y2 := y; y2 <= y+yRange; y2++ {
			yDist := y2 - y

			if f.IsSquare(x, y, xDist, yDist) {
				count += 1
			}
		}
	}

	return count
}

func (f Forest) TreeAt(x, y int) bool {
	if x >= f.width || y >= f.height {
		return false
	}
	t := f.matrix[y][x]
	return t
}
