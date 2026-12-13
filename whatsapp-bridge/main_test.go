package main

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestRequireAPIKey(t *testing.T) {
	ok := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(http.StatusNoContent) })
	cases := []struct {
		name, key, header string
		want              int
	}{
		{"valid key", "s3cret", "s3cret", http.StatusNoContent},
		{"wrong key", "s3cret", "nope", http.StatusUnauthorized},
		{"missing header", "s3cret", "", http.StatusUnauthorized},
		{"server key unset", "", "", http.StatusUnauthorized},
		{"server key unset, header sent", "", "anything", http.StatusUnauthorized},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			req := httptest.NewRequest(http.MethodGet, "/api/health", nil)
			if c.header != "" {
				req.Header.Set("X-API-KEY", c.header)
			}
			rec := httptest.NewRecorder()
			requireAPIKey(c.key, ok).ServeHTTP(rec, req)
			if rec.Code != c.want {
				t.Fatalf("got %d, want %d", rec.Code, c.want)
			}
		})
	}
}
