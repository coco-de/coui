/// The names the site's brightness is kept under — shared by the server
/// markup, the pre-paint script and the browser code.
library;

/// The document attribute the stylesheet keys off (`light` / `dark`).
const String kSiteThemeAttribute = 'data-theme';

/// The storage key the reader's choice is remembered under.
const String kSiteThemeStorageKey = 'jaspr:theme';

const String kSiteThemeRestoreScript =
    '(function(){var d=document.documentElement,t=null;'
    'try{t=localStorage.getItem("$kSiteThemeStorageKey")}catch(e){}'
    'if(t!=="dark"&&t!=="light")'
    't=matchMedia("(prefers-color-scheme: dark)").matches?"dark":"light";'
    'd.setAttribute("$kSiteThemeAttribute",t)})()';
