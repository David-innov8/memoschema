package httpapi

import (
	"net/http"

	"signoff/internal/httpapi/handlers"
)

// NewRouter wires HTTP paths. Keep this thin — no business rules here.
func NewRouter() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /api/v1/health", handlers.Health)
	return mux
}
