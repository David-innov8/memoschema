package handlers

import (
	"encoding/json"
	"net/http"
)

// Health answers "is the process up?" — no DB check yet (SO-01).
func Health(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]bool{"ok": true})
}
