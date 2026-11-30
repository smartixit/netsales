from pathlib import Path
import unittest

from inspect_android_apk import analyze_tls_bypass


TRUST_ALL = """
public final class TrustAll implements X509TrustManager {
    public void checkClientTrusted(X509Certificate[] chain, String authType) {
        Objects.requireNonNull(chain);
        Objects.requireNonNull(authType);
    }
    public void checkServerTrusted(X509Certificate[] chain, String authType) {
        Objects.requireNonNull(chain);
        Objects.requireNonNull(authType);
    }
    public X509Certificate[] getAcceptedIssuers() { return new X509Certificate[0]; }
}
"""

GLOBAL_OVERRIDE = """
SSLContext context = SSLContext.getInstance("TLS");
context.init(null, trustManagers, new SecureRandom());
HttpsURLConnection.setDefaultSSLSocketFactory(context.getSocketFactory());
"""


class AnalyzeTlsBypassTests(unittest.TestCase):
    def test_dormant_optional_bypass_is_reported_for_manual_review(self):
        blocking, review = analyze_tls_bypass(
            [("plugin/TrustAll.java", TRUST_ALL), ("plugin/Downloader.java", GLOBAL_OVERRIDE)],
            [b"production application"],
        )
        self.assertEqual(blocking, [])
        self.assertEqual(len(review), 1)
        self.assertIn("no matching application-side configuration reference", review[0])
        self.assertIn("TrustAll.java", review[0])
        self.assertIn("Downloader.java", review[0])

    def test_application_reference_makes_tls_bypass_blocking(self):
        blocking, review = analyze_tls_bypass(
            [("plugin/TrustAll.java", TRUST_ALL), ("plugin/Downloader.java", GLOBAL_OVERRIDE)],
            [b"configBypassTLSCertificateValidation"],
        )
        self.assertEqual(review, [])
        self.assertEqual(len(blocking), 1)
        self.assertIn("application-side bypass configuration reference", blocking[0])

    def test_safe_trust_manager_is_not_flagged_as_permissive(self):
        safe_manager = TRUST_ALL.replace(
            "Objects.requireNonNull(chain);",
            "chain[0].checkValidity();",
        )
        safe_manager = safe_manager.replace(
            "Objects.requireNonNull(authType);",
            "CertificateFactory.getInstance(authType);",
        )
        blocking, review = analyze_tls_bypass(
            [("plugin/SafeTrustManager.java", safe_manager), ("plugin/Downloader.java", GLOBAL_OVERRIDE)],
            [],
        )
        self.assertEqual(blocking, [])
        self.assertEqual(review, [])

    def test_application_source_reference_makes_tls_bypass_blocking(self):
        from tempfile import TemporaryDirectory

        with TemporaryDirectory() as temporary:
            source = Path(temporary) / "security.dart"
            source.write_text("Config.bypassTLSCertificateValidation")
            blocking, review = analyze_tls_bypass(
                [("plugin/TrustAll.java", TRUST_ALL), ("plugin/Downloader.java", GLOBAL_OVERRIDE)],
                [],
                Path(temporary),
            )
        self.assertEqual(review, [])
        self.assertEqual(len(blocking), 1)


if __name__ == "__main__":
    unittest.main()
