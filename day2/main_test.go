package day2

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

const pattern = "roygbv"

var patternLen = len(pattern)

type robotProgress struct {
	patternIndex  int // Current index in the pattern
	travelledDist int // Distance travelled
}

type color rune

// Part 1: Trace the robot's journey while running the program
// returning the total distance travelled.
func traceRobot(program string) int {
	progress := robotProgress{}

	for i := range program {
		c := color(program[i])
		progress = moveTo(progress, c)
	}
	return progress.travelledDist
}

func moveTo(progress robotProgress, toColor color) robotProgress {
	fromColor := color(pattern[progress.patternIndex])

	d := distance(fromColor, toColor)

	return robotProgress{
		patternIndex:  (progress.patternIndex + d) % patternLen,
		travelledDist: progress.travelledDist + d,
	}
}

func distance(from, to color) int {
	i := strings.Index(pattern, string(from))
	j := strings.Index(pattern, string(to))

	dist := j - i
	if dist < 1 {
		dist += patternLen
	}

	return dist
}

// Part 2: Rearrange the program so that the robot moves as far as possible in each step.
func rearrange(program string) int {
	// Build a map of the color => remaining count
	remaining := make(map[color]int)
	for i := range program {
		c := color(program[i])
		remaining[c]++
	}

	progress := robotProgress{}

	// Loop until there are no remaining instructions
	for len(remaining) > 0 {
		// Find an available color, that has the longest distance: go backwards in the pattern from the current index
		pIndex := progress.patternIndex
		dist := patternLen
		var c color
		for {
			c = color(pattern[pIndex])
			if remaining[c] > 0 {
				break
			}
			// Move the previous item in the pattern, wrapping around
			pIndex -= 1
			if pIndex < 0 {
				pIndex += patternLen
			}
			dist--

			// Prevent infinite loop
			if dist <= 0 {
				panic("unexpected state: back at the original index")
			}
		}

		// Remove from remaining
		remaining[c]--
		if remaining[c] == 0 {
			delete(remaining, c)
		}

		// Advance
		progress = moveTo(progress, c)
	}

	return progress.travelledDist
}

// --- Tests ---

func TestDay2Part1(t *testing.T) {
	testTrace(t, "roygbv", 11)
	testTrace(t, "vbgyor", 30)
	testTrace(t, "vvvvvv", 35)

	input, err := readInput()
	if err != nil {
		t.Errorf("Could not read input: %v", err)
	}
	testTrace(t, input, 3577)
}

func testTrace(t *testing.T, program string, expectedResult int) {
	result := traceRobot(program)
	if result != expectedResult {
		t.Errorf(`expected %v, got %v`, expectedResult, result)
	}
}

func TestDay2Part2(t *testing.T) {
	testRearrange(t, "vrvbvg", 33)
	testRearrange(t, "groovyyoyo", 55)
	testRearrange(t, "roygbvroygbvroygbv", 103)

	input, err := readInput()
	if err != nil {
		t.Errorf("Could not read input: %v", err)
	}
	testRearrange(t, input, 5947)
}

func testRearrange(t *testing.T, program string, expectedResult int) {
	result := rearrange(program)
	if result != expectedResult {
		t.Errorf(`expected %v, got %v`, expectedResult, result)
	}
}

// --- Input ---

func readInput() (string, error) {
	path := filepath.Join("input")
	str, err := os.ReadFile(path)

	if err != nil {
		return "", fmt.Errorf("Could not read file: %w", err)
	}

	return strings.TrimSpace(string(str)), nil
}
