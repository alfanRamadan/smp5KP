<?php

return [
    // Read by Laravel's TrustProxies middleware; included in config:cache.
    // Use * only when all application traffic passes through the reverse proxy.
    'proxies' => env('TRUSTED_PROXIES') ?: null,
];
