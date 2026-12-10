'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"assets/AssetManifest.bin": "96740d5e163bc5542e60601287753684",
"assets/AssetManifest.bin.json": "d8bbaa4a7810b96a75bc44f1e9eac8bd",
"assets/AssetManifest.json": "0c851402d57bfc820d959c1ec286e634",
"assets/assets/fonts/AtkinsonHyperlegible-Bold.ttf": "4de508efffb2d7043a48713a238812db",
"assets/assets/fonts/AtkinsonHyperlegible-Regular.ttf": "43b63ccfb94f25a68c23a34e556753d1",
"assets/assets/fonts/OFL-Atkinson.txt": "d7370c968457d6a437c72ef772f25ee9",
"assets/assets/fonts/OFL-OpenSans.txt": "2f74ec5e0b1fbcd6869e9224d7b4d600",
"assets/assets/fonts/OFL-Poppins.txt": "481fed197dac47775fb62cefafa2555e",
"assets/assets/fonts/OpenSans-Variable.ttf": "591d60b5878e7b8b62f7ea553dbdf8c2",
"assets/assets/fonts/Poppins-Bold.ttf": "92934d92f57e49fc6f61075c2aeb7689",
"assets/assets/fonts/Poppins-Medium.ttf": "20aaac2ef92cddeb0f12e67a443b0b9f",
"assets/assets/fonts/Poppins-Regular.ttf": "09acac7457bdcf80af5cc3d1116208c5",
"assets/assets/fonts/Poppins-SemiBold.ttf": "2c63e05091c7d89f6149c274971c7c23",
"assets/assets/icons/ar.svg": "3a50cabe44d61ff117b180dc4085c05e",
"assets/assets/icons/dokter.svg": "273eff3e9ae146cf4a66d0cea0dfdd12",
"assets/assets/icons/grafik.svg": "ea28ec691f5dc422f70cc1aa7faf9057",
"assets/assets/icons/jadwal.svg": "886af593ce1e3f5d7f7f1ce76c91c2f3",
"assets/assets/icons/lonceng.svg": "c69698f194ab3b6f963fd6ecb45ff33a",
"assets/assets/icons/nav_belanja.svg": "12135955cf099bf1e36e5d4514f938b4",
"assets/assets/icons/nav_beranda.svg": "c0ed1ca95488b6b4c63745bd5a803d70",
"assets/assets/icons/nav_edukasi.svg": "4c41fec9f311bd1f610ad8e4e0b48c01",
"assets/assets/icons/nav_layanan.svg": "4fc3808e2f6324725d97da9cab2e964a",
"assets/assets/icons/posyandu.svg": "cbd961090f3ef8b04c5e2e1b5787cf83",
"assets/assets/icons/resep.svg": "25e85cce12032a437fe3252a9f55269c",
"assets/assets/icons/riwayat.svg": "90f3e5c879e25b7da72940057cac2227",
"assets/assets/icons/setelan.svg": "4e88a0565b582caa018757a39f325a56",
"assets/assets/images/konten/artikel_stadiometer.jpg": "80b3a3117e34d05b08074918c133164c",
"assets/assets/images/konten/artikel_suplemen.jpg": "83170f0b3bc6232ab66b54cc8c0c7efa",
"assets/assets/images/konten/chatbot.jpg": "6e44cdd554c9782c5de3b26ec4d66bb6",
"assets/assets/images/konten/dokter_ahmad.jpg": "f7d2132210da51d60e4e8812a0d495b7",
"assets/assets/images/konten/labu_langkah_1.jpg": "c2f949d2004b42ee16d0d531b40de5ed",
"assets/assets/images/konten/labu_langkah_2.jpg": "941cb00c51a66d5783fd2bbcf9f20a3b",
"assets/assets/images/konten/labu_langkah_3.jpg": "49841e2d16dda25b4f5b3cff4da17388",
"assets/assets/images/konten/labu_langkah_4.jpg": "6f88ec198c1b0bc994c290249d2fe45a",
"assets/assets/images/konten/labu_langkah_5.jpg": "e9264a3e945e44d7844ac3ba3372ad21",
"assets/assets/images/konten/labu_langkah_6.jpg": "350097bfa4567b10013d9be923a2b075",
"assets/assets/images/konten/labu_langkah_7.jpg": "e99dc010e28b2091208e7407f46dfe3f",
"assets/assets/images/konten/posyandu_merpati.jpg": "f7d10c1202f965be85a69bbb4ba62fbb",
"assets/assets/images/konten/produk_blackmores.jpg": "dec6085147993f3d076161b83e3f4aa1",
"assets/assets/images/konten/produk_pediasure.jpg": "836a5567cc6cc0f50fceb6c47d839e98",
"assets/assets/images/konten/produk_prenagen.jpg": "0a07b77b08a1fb395f00af229ab0a59d",
"assets/assets/images/konten/produk_promina.jpg": "2b9415b5ef556279f9830466a3405a60",
"assets/assets/images/konten/resep_bubur_bayam.jpg": "5ea584d47be4e9ccddf20106fb21f92a",
"assets/assets/images/konten/resep_labu.jpg": "e582d4686dc2ae3704a4305595165189",
"assets/assets/images/konten/video_mpasi.jpg": "f31a562e3e1b0b90c27a222432259d5f",
"assets/assets/images/konten/video_suami.jpg": "479cee29dbc839fa25a677ecebbfb3b6",
"assets/assets/images/konten/video_vitamin.jpg": "8a7578aedea253cd4226c982d97272c3",
"assets/assets/images/logo.png": "2595695801624828dbbe68ce4a6319ae",
"assets/assets/images/onboarding_hamil.png": "0e0d49e0eaa017ab504340985cc62f0b",
"assets/assets/images/onboarding_imunisasi.png": "4239a065ebe6882abbe72f687797c276",
"assets/assets/images/onboarding_keluarga.png": "7c3bc308577f5619b6e91f8863055bf9",
"assets/docs/KEBIJAKAN_PRIVASI.md": "ffa9733c41fe4b9d4a8ea2ce59ae9a5f",
"assets/FontManifest.json": "6e768da995f39e88cd750cc1e68d81c6",
"assets/fonts/MaterialIcons-Regular.otf": "9cae557480c4c5e352cd8ee5b757d4bc",
"assets/NOTICES": "ea72295b41640855c1be582e17496067",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "825e75415ebd366b740bb49659d7a5c6",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"canvaskit/canvaskit.js": "728b2d477d9b8c14593d4f9b82b484f3",
"canvaskit/canvaskit.js.symbols": "27361387bc24144b46a745f1afe92b50",
"canvaskit/canvaskit.wasm": "a37f2b0af4995714de856e21e882325c",
"canvaskit/chromium/canvaskit.js": "8191e843020c832c9cf8852a4b909d4c",
"canvaskit/chromium/canvaskit.js.symbols": "f7c5e5502d577306fb6d530b1864ff86",
"canvaskit/chromium/canvaskit.wasm": "c054c2c892172308ca5a0bd1d7a7754b",
"canvaskit/skwasm.js": "ea559890a088fe28b4ddf70e17e60052",
"canvaskit/skwasm.js.symbols": "9fe690d47b904d72c7d020bd303adf16",
"canvaskit/skwasm.wasm": "1c93738510f202d9ff44d36a4760126b",
"favicon.png": "757f157b3a2de0dffeab6057b4416b01",
"flutter.js": "83d881c1dbb6d6bcd6b42e274605b69c",
"flutter_bootstrap.js": "a71e9f579ce4fc010fea8d67f7d94615",
"icons/Icon-192.png": "82e40712107e689953c557dba68ef31d",
"icons/Icon-512.png": "23a7ba7df7bf470cdfc3a000cfdec069",
"icons/Icon-maskable-192.png": "782148804d0a2b78a2de3d97ef8fde90",
"icons/Icon-maskable-512.png": "d8a0162b6e79f4723558c3d3a9080cec",
"index.html": "b57548c1a9a0404a5d2ff247589ca408",
"/": "b57548c1a9a0404a5d2ff247589ca408",
"main.dart.js": "2494ac3457c8c83f9cf31a190d83742d",
"manifest.json": "c75140289dfc1ccd3bb64b2ab0ecc619",
"version.json": "897d7fc94dee552fbbfbf927086efa42"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
