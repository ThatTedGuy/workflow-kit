// Sample Go file for the code check tests.
package sample

import "strings"

type Item struct {
	Name string
}

func (i *Item) Describe(prefix string) string {
	raw := `raw { string`
	parts := strings.Split(i.Name, ",")
	if len(parts) > 1 {
		return prefix + parts[0]
	}
	return prefix + raw
}

func short() int {
	return 1
}
