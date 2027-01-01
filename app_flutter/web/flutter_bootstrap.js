{{flutter_js}}
{{flutter_build_config}}

// Keep all fallback font requests same-origin so air-gapped / LAN deployments
// never contact fonts.gstatic.com.
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: 'fonts/',
  },
});
