// Starts Blazor and sets up page-wide helpers. Load after _framework/blazor.webassembly.js.
(function () {
    function showBootFailure(message, err) {
        var app = document.getElementById('app');
        if (app) {
            app.textContent = message;
        }
        if (err) {
            console.error(err);
        }
    }

    function applySiteIcon() {
        var path = location.pathname.replace(/\/+$/, '').toLowerCase();
        var sports = path === '/sports';
        var familyEvents = path === '/familyevents' || path.indexOf('/familyevents/') === 0;
        var icon = document.querySelector('link[rel="icon"]');
        var apple = document.querySelector('link[rel="apple-touch-icon"]');
        var manifest = document.querySelector('link[rel="manifest"]');
        var appTitle = document.querySelector('meta[name="apple-mobile-web-app-title"]');
        var sportsIcon = 'icons/hammer-sports.png';
        if (icon) {
            icon.href = familyEvents ? 'icons/hammer-family-events-96.png'
                : sports ? sportsIcon
                : 'favicon-96x96.png?v=3';
        }
        if (apple) {
            apple.href = familyEvents ? 'icons/hammer-family-events-180.png'
                : sports ? sportsIcon
                : 'apple-icon.png?v=3';
        }
        if (manifest) {
            manifest.href = familyEvents ? 'manifest-family-events.json' : 'manifest.json';
        }
        if (appTitle) {
            appTitle.content = familyEvents ? 'Family Events' : 'Sports';
        }
    }

    function startBlazor() {
        if (typeof Blazor === 'undefined') {
            showBootFailure(
                'Could not load Blazor (/_framework/blazor.webassembly.js returned 404). Stop the Client dev server, run dotnet build on Client, dotnet run --no-build, then hard refresh (Ctrl+F5).');
            return;
        }

        applySiteIcon();
        Blazor.start().then(function () {
            function watch(methodName) {
                var original = history[methodName];
                history[methodName] = function () {
                    var result = original.apply(history, arguments);
                    applySiteIcon();
                    return result;
                };
            }
            watch('pushState');
            watch('replaceState');
            window.addEventListener('popstate', applySiteIcon);
            applySiteIcon();
        }).catch(function (err) {
            var detail = err && (err.message || String(err));
            showBootFailure(
                'The app failed to start. Try a hard refresh (Ctrl+F5). Stop and restart the Client project if you rebuilt while it was running, then reload.'
                + (detail ? ' ' + detail : ''),
                err);
        });
    }

    startBlazor();
})();

window.photoshootSetPasswordCookie = function (value) {
    var secure = location.protocol === 'https:' ? '; Secure' : '';
    if (!value) {
        document.cookie = 'photoshoot_password=; Path=/; Max-Age=0; SameSite=Lax' + secure;
        return;
    }
    document.cookie = 'photoshoot_password=' + encodeURIComponent(value) + '; Path=/; Max-Age=2592000; SameSite=Lax' + secure;
};

// Photo library viewer: stops the page behind the full-screen viewer from scrolling, and closes the viewer
// with the browser's Back so the address bar and history stay in step.
window.photoLibraryViewer = {
    lockScroll: function (on) {
        document.documentElement.style.overflow = on ? 'hidden' : '';
    },
    back: function () {
        history.back();
    }
};

if ('serviceWorker' in navigator) {
    navigator.serviceWorker.register('service-worker.js', { updateViaCache: 'none' });
    var refreshing = false;
    // Reload only when a new version replaces a running one. On a first visit the worker takes
    // control right after install, and reloading then would discard whatever the visitor just did.
    var hadController = !!navigator.serviceWorker.controller;
    navigator.serviceWorker.addEventListener('controllerchange', function () {
        if (refreshing || !hadController) {
            return;
        }
        refreshing = true;
        window.location.reload();
    });
}
