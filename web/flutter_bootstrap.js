{{flutter_js}}
{{flutter_build_config}}

// main.dart.js has the same name in every release. Adding this build's
// version to its address makes browsers and installed apps fetch the new app
// after each deploy instead of running a cached old one.
(function () {
  var version = {{flutter_service_worker_version}};
  if (!version) return;
  for (var build of _flutter.buildConfig.builds) {
    if (build.mainJsPath) {
      build.mainJsPath += '?v=' + encodeURIComponent(version);
    }
  }
})();

_flutter.loader.load();
