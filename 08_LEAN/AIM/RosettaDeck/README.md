# The 18.313x explainer

This folder is the built 18.313x explainer: a static page (`index.html` and `assets/`) with relative
asset paths, so it runs from any subpath of a static web host. It needs no key and no server-side
code. Serve the folder over http (for example `python3 -m http.server --directory Lean/AIM/RosettaDeck`);
the page loads a module script, which a browser refuses from a `file://` address.

This folder is build output of a Vite project and is not edited by hand. The project builds with:

```
npm ci
npm run build
```

The output is `dist/`, and its contents are copied here unchanged. The page must be served over http, not opened as a local file.
