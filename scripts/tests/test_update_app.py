import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from update_app import PACKAGE, certificates, metadata, validate_update


class UpdateValidation(unittest.TestCase):
    def test_factory_or_other_package_is_rejected(self):
        with self.assertRaises(ValueError):
            metadata("package: name='com.other.app' versionCode='100' versionName='1.0'")
        self.assertEqual(metadata(f"package: name='{PACKAGE}' versionCode='5' versionName='0.1.4'"), (5, '0.1.4'))

    def test_mismatched_identity_and_downgrade_stop_before_install(self):
        with self.assertRaises(ValueError):
            validate_update(6, 5, ('a',), ('b',))
        with self.assertRaises(ValueError):
            validate_update(4, 5, ('a',), ('a',))
        self.assertFalse(validate_update(5, 5, ('a',), ('a',)))
        self.assertTrue(validate_update(6, 5, ('a',), ('a',)))

    def test_missing_signature_cannot_be_accepted(self):
        with self.assertRaises(ValueError):
            certificates('DOES NOT VERIFY')
        self.assertEqual(certificates('Signer #1 certificate SHA-256 digest: ' + 'A' * 64), ('a' * 64,))


if __name__ == '__main__':
    unittest.main()
