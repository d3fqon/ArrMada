// Package pavillon : middleware Traefik d'ArrMada. Ajoute aux pages web des applis (Jellyfin, Navidrome…) une petite
// languette au bord gauche de l'écran : un lien vers l'accueil. Simple lien et CSS, sans JavaScript (passe les
// règles de sécurité des applis, ne touche pas à leur fonctionnement). Seules les pages HTML demandées par le
// navigateur sont modifiées : jamais les vidéos, la musique, les API ni les cadres (iframe).
package pavillon

import (
	"bytes"
	"context"
	"net/http"
	"strings"
)

// Config : accueil = adresse du bouton ; domaine + sites = sous-domaines décorés (vide = toutes les pages).
type Config struct {
	Accueil string `json:"accueil,omitempty"`
	Domaine string `json:"domaine,omitempty"`
	Sites   string `json:"sites,omitempty"`
}

// CreateConfig : configuration par défaut.
func CreateConfig() *Config { return &Config{} }

// Pavillon : le middleware.
type Pavillon struct {
	next    http.Handler
	domaine string
	sites   map[string]bool
	html    []byte
}

const tailleMax = 8 << 20 // au-delà, la page passe telle quelle

// New : crée le middleware.
func New(ctx context.Context, next http.Handler, c *Config, name string) (http.Handler, error) {
	p := &Pavillon{next: next, domaine: strings.ToLower(strings.TrimSpace(c.Domaine)), sites: map[string]bool{}}
	for _, s := range strings.Split(c.Sites, ",") {
		s = strings.ToLower(strings.TrimSpace(s))
		if s != "" {
			p.sites[s] = true
		}
	}
	accueil := c.Accueil
	if accueil == "" {
		accueil = "/"
	}
	p.html = []byte(fragment(accueil))
	return p, nil
}

func fragment(accueil string) string {
	accueil = strings.NewReplacer(`"`, "%22", "<", "%3C", ">", "%3E").Replace(accueil)
	return `<style>#arrmada-pavillon{all:initial;position:fixed;left:0;top:50%;transform:translateY(-50%);z-index:2147483647;` +
		`display:flex;align-items:center;justify-content:center;box-sizing:border-box;width:30px;height:46px;` +
		`padding:0 2px 0 0;border-radius:0 14px 14px 0;background:#111;opacity:.55;cursor:pointer;` +
		`box-shadow:0 2px 8px rgba(0,0,0,.45);transition:opacity .2s}` +
		`#arrmada-pavillon:hover,#arrmada-pavillon:focus-visible{opacity:1}` +
		`#arrmada-pavillon svg{display:block;width:22px;height:22px}` +
		`body:has(.videoPlayerContainer) #arrmada-pavillon{display:none}` +
		`@media print{#arrmada-pavillon{display:none}}</style>` +
		`<a id="arrmada-pavillon" href="` + accueil + `" target="_top" title="Retour à l'accueil ArrMada" aria-label="Retour à l'accueil ArrMada">` +
		`<svg viewBox="0 0 24 24" aria-hidden="true"><g fill="#e4e8eb"><rect x="4" y="2.5" width="16" height="10.5" rx="1.6"/>` +
		`<circle cx="3.6" cy="15.4" r="1.5"/><circle cx="5" cy="14.2" r="1.5"/><circle cx="20.4" cy="15.4" r="1.5"/><circle cx="19" cy="14.2" r="1.5"/>` +
		`<circle cx="3.6" cy="21.6" r="1.5"/><circle cx="5" cy="22.8" r="1.5"/><circle cx="20.4" cy="21.6" r="1.5"/><circle cx="19" cy="22.8" r="1.5"/></g>` +
		`<g fill="#111"><circle cx="8.7" cy="7.2" r="1.7"/><circle cx="15.3" cy="7.2" r="1.7"/><rect x="10.6" y="6.5" width="2.8" height="1.4"/></g>` +
		`<path d="M5 15L19 22M19 15L5 22" stroke="#e4e8eb" stroke-width="2.2" stroke-linecap="round"/></svg></a>`
}

// concerne : une page (document) demandée par le navigateur, sur un site décoré.
func (p *Pavillon) concerne(r *http.Request) bool {
	if r.Method != http.MethodGet || r.Header.Get("Upgrade") != "" {
		return false
	}
	if d := r.Header.Get("Sec-Fetch-Dest"); d != "" {
		if d != "document" {
			return false
		}
	} else if !strings.Contains(r.Header.Get("Accept"), "text/html") {
		return false
	}
	if len(p.sites) == 0 {
		return true
	}
	h := strings.ToLower(r.Host)
	if i := strings.IndexByte(h, ':'); i >= 0 {
		h = h[:i]
	}
	suffixe := "." + p.domaine
	if p.domaine == "" || !strings.HasSuffix(h, suffixe) {
		return false
	}
	return p.sites[strings.TrimSuffix(h, suffixe)]
}

func (p *Pavillon) ServeHTTP(rw http.ResponseWriter, r *http.Request) {
	if !p.concerne(r) {
		p.next.ServeHTTP(rw, r)
		return
	}
	// Page non compressée par l'appli (Traefik la recompresse ensuite) et jamais un « 304 » d'une ancienne version.
	r.Header.Del("Accept-Encoding")
	r.Header.Del("If-None-Match")
	r.Header.Del("If-Modified-Since")
	e := &ecrivain{rw: rw}
	p.next.ServeHTTP(e, r)
	if !e.capte {
		return
	}
	corps := e.buf.Bytes()
	if !bytes.Contains(corps, []byte(`id="arrmada-pavillon"`)) {
		i := bytes.LastIndex(corps, []byte("</body>"))
		if i < 0 {
			i = bytes.LastIndex(corps, []byte("</BODY>"))
		}
		if i < 0 {
			i = len(corps)
		}
		neuf := make([]byte, 0, len(corps)+len(p.html))
		neuf = append(neuf, corps[:i]...)
		neuf = append(neuf, p.html...)
		neuf = append(neuf, corps[i:]...)
		corps = neuf
	}
	h := rw.Header()
	h.Del("Content-Length")
	h.Del("ETag")
	h.Del("Last-Modified")
	rw.WriteHeader(e.code)
	_, _ = rw.Write(corps)
}

// ecrivain : garde de côté une page HTML complète ; tout le reste passe directement.
type ecrivain struct {
	rw     http.ResponseWriter
	buf    bytes.Buffer
	code   int
	decide bool
	capte  bool
}

func (e *ecrivain) Header() http.Header { return e.rw.Header() }

func (e *ecrivain) WriteHeader(code int) {
	if e.decide {
		return
	}
	e.decide = true
	e.code = code
	h := e.rw.Header()
	if code == http.StatusOK && h.Get("Content-Encoding") == "" &&
		strings.HasPrefix(strings.ToLower(h.Get("Content-Type")), "text/html") {
		e.capte = true
		return
	}
	e.rw.WriteHeader(code)
}

func (e *ecrivain) Write(b []byte) (int, error) {
	if !e.decide {
		e.WriteHeader(http.StatusOK)
	}
	if !e.capte {
		return e.rw.Write(b)
	}
	if e.buf.Len()+len(b) > tailleMax { // page géante : on renonce, tout part tel quel
		e.capte = false
		e.rw.WriteHeader(e.code)
		if _, err := e.rw.Write(e.buf.Bytes()); err != nil {
			return 0, err
		}
		e.buf.Reset()
		return e.rw.Write(b)
	}
	return e.buf.Write(b)
}

func (e *ecrivain) Flush() {
	if e.capte {
		return
	}
	if f, ok := e.rw.(http.Flusher); ok {
		f.Flush()
	}
}
