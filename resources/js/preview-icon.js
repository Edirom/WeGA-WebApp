/**
 * Lazily loads preview images and inlines SVG files so site CSS can style them.
 * Portrait previews without a data-url are resolved from their containing link's
 * portrait.html endpoint.
 */
class WegaPreviewIcon extends HTMLElement {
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

    disconnectedCallback() {
        this.observer?.disconnect();
    }

    attributeChangedCallback(name, oldValue, newValue) {
        if (name === 'href' && oldValue !== newValue) this.updateLinkSemantics();
    }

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

    handleClick = (event) => {
        if (event.defaultPrevented || event.button !== 0 || event.shiftKey || event.altKey) return;
        const href = this.getAttribute('href');
        if (!href) return;

        if (event.metaKey || event.ctrlKey) {
            window.open(href, '_blank');
            return;
        }
        event.preventDefault();
        window.location.assign(href);
    };

    handleAuxClick = (event) => {
        if (event.button !== 1) return;
        const href = this.getAttribute('href');
        if (!href) return;

        event.preventDefault();
        window.open(href, '_blank');
    };

    handleKeydown = (event) => {
        if (event.key !== 'Enter' && event.key !== ' ') return;
        const href = this.getAttribute('href');
        if (!href) return;

        event.preventDefault();
        window.location.assign(href);
    };

    static get observedAttributes() {
        return ['href'];
    }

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
            image.src = url;
            this.replaceChildren(image);
        }
    }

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

        this.replaceChildren(document.importNode(image, true));
    }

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
                    /url\s*\(\s*(['\"]?)(?!#)/i.test(value) ||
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

    typeFromUrl(url) {
        const pathname = new URL(url, document.baseURI).pathname;
        return pathname.toLowerCase().endsWith('.svg') ? 'svg' : 'bitmap';
    }
}

if (!customElements.get('wega-preview-icon')) {
    customElements.define('wega-preview-icon', WegaPreviewIcon);
}
