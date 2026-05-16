import type { APIRoute } from 'astro';

// Android App Links verification payload.
// SHA-256 fingerprint is the customer app release/upload signing certificate.
export const GET: APIRoute = () => {
  const payload = [
    {
      relation: ['delegate_permission/common.handle_all_urls'],
      target: {
        namespace: 'android_app',
        package_name: 'com.suniltrading.app',
        sha256_cert_fingerprints: [
          '94:D0:2F:0C:1F:95:A1:BD:C9:C1:F1:87:1A:BD:21:E4:B6:0C:F2:E4:3E:A6:EB:42:88:30:07:D7:43:9B:8D:5F',
        ],
      },
    },
  ];

  return new Response(JSON.stringify(payload, null, 2), {
    headers: { 'Content-Type': 'application/json' },
  });
};
