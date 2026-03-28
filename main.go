package main

import (
	"log"
	"time"
)

func main() {
	log.SetFlags(log.Ldate | log.Ltime | log.Lshortfile)

	// Simulate logging
	for i := range 100 {
		log.Printf("This is log number %d\n", i)
		time.Sleep(1 * time.Second)
	}
}
