// Fixes for the OpenFreeMap "Liberty" basemap, applied to every map the app
// creates. Both only stop console noise; neither changes what is drawn.
//
// 1. Missing sprite images ("Image ferry_terminal could not be loaded").
//    MapLibre fires `styleimagemissing` and, if the image is still missing
//    when the handler returns, logs a warning. The Flutter plugin's own
//    handler is async (it checks the asset manifest first), so it always
//    answers too late. Answering synchronously with a 1x1 transparent image
//    is MapLibre's documented fix and covers any id, not a fixed list.
//    A placeholder never blocks a real image: hasImage() reports it as
//    absent (the plugin only adds an image it believes is missing), and
//    addImage() replaces it instead of failing on a duplicate id.
//
// 2. "Expected value to be of type number, but found null instead."
//    Some style expressions read a number many features do not carry:
//    building heights, POI rank, road ref_length, boundary admin_level.
//    MapLibre already treats such a filter as false and such a paint value
//    as its default (0), but logs each one. The style is rewritten before
//    it loads so missing values take those same outcomes silently: a
//    numeric comparison is guarded by `has`, a height falls back to 0.
(function () {
  if (!window.maplibregl || typeof maplibregl.Map !== 'function') return;

  var BaseMap = maplibregl.Map;
  var EMPTY = { width: 1, height: 1, data: new Uint8Array(4) };
  var NUMERIC = { rank: true, admin_level: true, ref_length: true };
  var COMPARE = { '<': true, '<=': true, '>': true, '>=': true, '==': true, '!=': true };
  var HEIGHTS = { 'fill-extrusion-height': true, 'fill-extrusion-base': true };

  function guardFilter(expr) {
    if (!Array.isArray(expr)) return expr;
    var arg = expr[1];
    if (COMPARE[expr[0]] && Array.isArray(arg) && arg[0] === 'get' && NUMERIC[arg[1]]) {
      return ['all', ['has', arg[1]], expr];
    }
    return expr.map(guardFilter);
  }

  function fixStyle(previous, next) {
    if (!next || !Array.isArray(next.layers)) return next;
    var layers = next.layers.map(function (layer) {
      var out = Object.assign({}, layer);
      if (layer.filter) out.filter = guardFilter(layer.filter);
      if (layer.paint) {
        out.paint = Object.assign({}, layer.paint);
        Object.keys(HEIGHTS).forEach(function (key) {
          var value = out.paint[key];
          if (Array.isArray(value) && value[0] === 'get') out.paint[key] = ['coalesce', value, 0];
        });
      }
      return out;
    });
    return Object.assign({}, next, { layers: layers });
  }

  class AruverseMap extends BaseMap {
    constructor(options) {
      var style = options && options.style;
      // A style URL is loaded through setStyle so it can be transformed.
      var deferred = typeof style === 'string';
      super(deferred ? Object.assign({}, options, { style: undefined }) : options);
      this._aruPlaceholders = new Set();
      this.on('styleimagemissing', (event) => {
        var id = event && event.id;
        if (!id || super.hasImage(id)) return;
        super.addImage(id, EMPTY);
        this._aruPlaceholders.add(id);
      });
      if (deferred) this.setStyle(style, { transformStyle: fixStyle });
    }

    setStyle(style, options) {
      var opts = Object.assign({}, options);
      if (!opts.transformStyle) opts.transformStyle = fixStyle;
      return super.setStyle(style, opts);
    }

    hasImage(id) {
      if (this._aruPlaceholders && this._aruPlaceholders.has(id)) return false;
      return super.hasImage(id);
    }

    addImage(id, image, options) {
      if (this._aruPlaceholders && this._aruPlaceholders.delete(id)) {
        super.removeImage(id);
      }
      return super.addImage(id, image, options);
    }
  }

  maplibregl.Map = AruverseMap;
})();
