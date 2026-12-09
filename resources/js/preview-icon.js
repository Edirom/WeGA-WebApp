/**
 * A lazy-loading preview image/icon that can also act as a document link.
 *
 * Element interface:
 * - `href` (optional): document URL. Adds link semantics and navigates on click,
 *   Enter, or Space; Ctrl/Cmd-click, Shift-click, and middle-click open a new
 *   browsing context. When no `data-url` is present, this must be an `.html`
 *   document URL and is used to
 *   request the portrait endpoint. Without `href`, the icon is not interactive.
 * - `data-url` (optional): direct image/icon URL. If present, it takes precedence
 *   over portrait lookup. `.svg` URLs are detected from the pathname; all other
 *   paths are treated as bitmap images.
 * - `data-type` (optional): explicitly set to `svg` or `bitmap` to override URL
 *   extension detection.
 * - `data-image-class` (optional): class for a generated bitmap `<img>` and,
 *   unless overridden, an inline SVG. Defaults to `img-fluid` for bitmap images.
 * - `data-svg-class` (optional): class applied to an inline SVG; takes precedence
 *   over `data-image-class`.
 * - `alt` (optional): bitmap alternative text or inline SVG accessible label.
 *   Defaults to `preview-icon`.
 * - `class` (optional): classes applied to the custom element itself, e.g.
 *   `pull-left`. The element remains in the DOM after loading, with the resulting
 *   `<img>` or inline `<svg>` as its child.
 *
 * A Font Awesome spinner is shown while waiting/loading. The request starts when
 * the element intersects the viewport (or immediately without IntersectionObserver).
 * Content is kept in the light DOM so site CSS can style the image and inline SVG.
 * Direct SVG content is fetched, parsed, and stripped of scripts, embedded HTML,
 * event handlers, external references, and CSS imports before being inlined.
 * Portrait mode requests `<document-path>/portrait.html` and uses its first `<img>`.
 * Failed requests replace the spinner with a non-interactive image placeholder icon.
 * Bitmap and portrait images are only considered loaded after their load event;
 * failed/broken image responses therefore enter the same placeholder path.
 *
 * Example direct icon: `<wega-preview-icon href="/de/A012345.html"
 * data-url="/resources/img/icons/icon.svg" data-type="svg" alt="Preview" />`.
 * Example portrait: `<wega-preview-icon href="/de/A012345.html" alt="Portrait" />`.
 */
class WegaPreviewIcon extends HTMLElement {
    /** Start observation and install the link behavior when the element enters the DOM. */
    connectedCallback() {
        this.updateLinkSemantics();
        if (!this.eventsBound) {
            this.addEventListener('click', this.handleClick);
            this.addEventListener('auxclick', this.handleAuxClick);
            this.addEventListener('keydown', this.handleKeydown);
            this.eventsBound = true;
        }
        if (!this.hasChildNodes()) {
            const spinner = document.createElement('i');
            spinner.className = 'fa fa-spinner fa-spin fa-2x spinner';
            spinner.setAttribute('aria-hidden', 'true');
            this.appendChild(spinner);
        }

        if ('IntersectionObserver' in window) {
            this.observer = new IntersectionObserver((entries) => {
                if (entries.some((entry) => entry.isIntersecting)) {
                    this.observer.disconnect();
                    this.load();
                }
            });
            this.observer.observe(this);
        } else {
            this.load();
        }
    }

    /** Stop observing when removed; listeners stay attached if the element is reinserted. */
    disconnectedCallback() {
        this.observer?.disconnect();
    }

    /** Keep keyboard and cursor link semantics synchronized with template-populated href. */
    attributeChangedCallback(name, oldValue, newValue) {
        if (name === 'href' && oldValue !== newValue) this.updateLinkSemantics();
    }

    /** Add keyboard focus, link role and pointer styling only when href is available. */
    updateLinkSemantics() {
        if (this.hasAttribute('href')) {
            this.setAttribute('role', 'link');
            if (!this.hasAttribute('tabindex')) this.tabIndex = 0;
            this.classList.add('preview-icon-link');
        } else {
            this.removeAttribute('role');
            this.removeAttribute('tabindex');
            this.classList.remove('preview-icon-link');
        }
    }

    /** Navigate on a left click; modified clicks open another browsing context. */
    handleClick = (event) => {
        if (event.defaultPrevented || event.button !== 0) return;
        const href = this.getAttribute('href');
        if (!href) return;

        if (event.metaKey || event.ctrlKey || event.shiftKey) {
            event.preventDefault();
            window.open(href, '_blank', 'noopener');
            return;
        }
        event.preventDefault();
        window.location.assign(href);
    };

    /** Open a new tab for a middle-button click, like a standard anchor. */
    handleAuxClick = (event) => {
        if (event.button !== 1) return;
        const href = this.getAttribute('href');
        if (!href) return;

        event.preventDefault();
        window.open(href, '_blank', 'noopener');
    };

    /** Support Enter and Space activation for keyboard users. */
    handleKeydown = (event) => {
        if (event.key !== 'Enter' && event.key !== ' ') return;
        const href = this.getAttribute('href');
        if (!href) return;

        event.preventDefault();
        if (event.key === 'Enter' && (event.metaKey || event.ctrlKey || event.shiftKey)) {
            window.open(href, '_blank', 'noopener');
        } else {
            window.location.assign(href);
        }
    };

    /** Observe href because templating may add it after the custom element is connected. */
    static get observedAttributes() {
        return ['href'];
    }

    /** Resolve and render the configured direct icon or fallback portrait. */
    async load() {
        if (this.loading || this.loaded) return;
        this.loading = true;

        try {
            if (this.dataset.url) {
                await this.loadIcon(this.dataset.url);
            } else {
                await this.loadPortrait();
            }
            this.loaded = true;
        } catch (error) {
            console.error('Unable to load preview icon:', error);
            const fallback = document.createElement('i');
            fallback.className = 'fa fa-image preview-icon-error spinner';
            fallback.setAttribute('aria-hidden', 'true');
            this.replaceChildren(fallback);
        } finally {
            this.loading = false;
        }
    }

    /** Render a direct bitmap URL as an img, or fetch and inline an SVG URL. */
    async loadIcon(url) {
        const type = this.dataset.type || this.typeFromUrl(url);
        if (type === 'svg') {
            const response = await fetch(url);
            if (!response.ok) throw new Error(`Icon request failed (${response.status})`);
            const source = await response.text();
            this.replaceChildren(this.createSvg(source));
        } else {
            const image = document.createElement('img');
            image.className = this.getAttribute('data-image-class') || 'img-fluid';
            image.alt = this.getAttribute('alt') || 'preview-icon';
            await this.showImage(image, url);
        }
    }

    /** Fetch the document's portrait fragment and copy its first image into this element. */
    async loadPortrait() {
        const href = this.getAttribute('href');
        if (!href || !/\.html$/.test(new URL(href, document.baseURI).pathname)) {
            throw new Error('Portrait preview element does not target an HTML document');
        }

        const portraitUrl = new URL(href, document.baseURI);
        portraitUrl.pathname = portraitUrl.pathname.replace(/\.html$/, '/portrait.html');
        const response = await fetch(portraitUrl);
        if (!response.ok) throw new Error(`Portrait request failed (${response.status})`);

        const html = await response.text();
        const documentFragment = new DOMParser().parseFromString(html, 'text/html');
        const image = documentFragment.querySelector('img');
        if (!image) throw new Error('Portrait response did not contain an image');

        await this.showImage(document.importNode(image, true));
    }

    /** Insert an image and wait for its load/error event so failures reach load(). */
    showImage(image, src = image.src) {
        return new Promise((resolve, reject) => {
            const onLoad = () => {
                cleanup();
                this.replaceChildren(image);
                resolve();
            };
            const onError = () => {
                cleanup();
                reject(new Error(`Image failed to load: ${src}`));
            };
            const cleanup = () => {
                image.removeEventListener('load', onLoad);
                image.removeEventListener('error', onError);
            };

            image.addEventListener('load', onLoad);
            image.addEventListener('error', onError);
            image.src = src;
            if (image.complete) {
                if (image.naturalWidth > 0) onLoad();
                else onError();
            }
        });
    }

    /** Parse and sanitize fetched SVG markup before inserting it into the live document. */
    createSvg(source) {
        const parsed = new DOMParser().parseFromString(source, 'image/svg+xml');
        const svg = parsed.documentElement;
        if (svg.localName !== 'svg' || svg.namespaceURI !== 'http://www.w3.org/2000/svg' || parsed.querySelector('parsererror')) {
            throw new Error('Icon response is not valid SVG');
        }

        svg.querySelectorAll('script, style, foreignObject, iframe, object, embed').forEach((node) => node.remove());
        [svg, ...svg.querySelectorAll('*')].forEach((node) => {
            Array.from(node.attributes).forEach((attribute) => {
                const name = attribute.name.toLowerCase();
                const value = attribute.value.trim();
                if (name.startsWith('on') ||
                    ((name === 'href' || name === 'xlink:href') && value && !value.startsWith('#')) ||
                    /url\s*\((?!\s*['"]?#)/i.test(value) ||
                    (name === 'style' && /@import/i.test(value))) {
                    node.removeAttribute(attribute.name);
                }
            });
        });

        const importedSvg = document.importNode(svg, true);
        const className = this.getAttribute('data-svg-class') || this.getAttribute('data-image-class');
        if (className) importedSvg.setAttribute('class', className);
        importedSvg.setAttribute('role', 'img');
        importedSvg.setAttribute('aria-label', this.getAttribute('alt') || 'preview-icon');
        return importedSvg;
    }

    /** Infer the format from the URL pathname, excluding query strings and fragments. */
    typeFromUrl(url) {
        const pathname = new URL(url, document.baseURI).pathname;
        return pathname.toLowerCase().endsWith('.svg') ? 'svg' : 'bitmap';
    }
}

if (!customElements.get('wega-preview-icon')) {
    customElements.define('wega-preview-icon', WegaPreviewIcon);
}
