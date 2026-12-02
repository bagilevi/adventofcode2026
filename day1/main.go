package main

import (
	"bufio"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
)

func main() {
	containerIds, err := getContainerIds()
	if err != nil {
		log.Fatal(err)
	}

	var (
		r       []int
		a, b, c int
	)

	r = getFrequent(containerIds, 3, true)
	fmt.Println(r)

	a, b, c = r[0], r[1], r[2]
	fmt.Println("Result:", a*b*c)

	r = getFrequent(containerIds, 3, false)
	fmt.Println(r)
	a, b, c = r[0], r[1], r[2]
	fmt.Println("Result:", a*b*c)
}

func getContainerIds() ([]int, error) {
	fmt.Println("Reading input...")

	path := filepath.Join("input")
	f, err := os.Open(path)
	if err != nil {
		return nil, fmt.Errorf("Could not open file: %w", err)
	}
	defer f.Close()

	var containerIds []int
	scanner := bufio.NewScanner(f)
	for line := 1; scanner.Scan(); line++ {
		text := strings.TrimSpace(scanner.Text())
		if text == "" {
			continue // skip blank lines
		}
		n, err := strconv.Atoi(text)
		if err != nil {
			return nil, fmt.Errorf("line %d: bad integer %q: %w", line, text, err)
		}
		containerIds = append(containerIds, n)
	}

	if err := scanner.Err(); err != nil {
		return nil, (fmt.Errorf("Error scanning: %w", err))
	}

	return containerIds, nil
}

func getFrequent(nums []int, limit int, mostFrequent bool) []int {
	counts := make(map[int]int)

	for _, v := range nums {
		// fmt.Println("incrementing ", v)
		counts[v]++
	}

	uniqueNums := make([]int, 0, len(counts))
	for num := range counts {
		uniqueNums = append(uniqueNums, num)
	}

	sort.Slice(uniqueNums, func(i, j int) bool {
		n, m := uniqueNums[i], uniqueNums[j]
		if counts[n] != counts[m] {
			// Return true if i must sort before j.
			// Since we want the higher number first, so return true if the first is bigger than the second.
			if mostFrequent {
				return counts[n] > counts[m]
			} else {
				return counts[m] > counts[n]
			}
		} else {
			// Tie-break by key so the result is deterministic
			return n > m
		}
	})

	if len(uniqueNums) < limit {
		limit = len(uniqueNums)
	}
	return uniqueNums[:limit]
}
