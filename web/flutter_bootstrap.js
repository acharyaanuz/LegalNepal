// flutter_bootstrap.js
// Custom Flutter web initialization

(function () {
  'use strict';

  // Load Flutter
  var script = document.createElement('script');
  script.src = 'flutter.js';
  script.onload = function () {
    // Initialize Flutter with custom configuration
    flutter.loadEntrypoint({
      serviceWorker: {
        serviceWorkerVersion: null,
      },
      onEntrypointLoaded: function (engineInitializer) {
        engineInitializer.initializeEngine({
          hostElement: document.querySelector('flutter-view') || document.body,
          renderer: 'canvaskit',
        }).then(function (appRunner) {
          appRunner.runApp();
        });
      },
    });
  };
  document.head.appendChild(script);
})();