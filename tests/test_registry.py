import importlib.util
import io
import pathlib
import unittest
import urllib.error
from unittest.mock import patch

path = pathlib.Path(__file__).parents[1] / '.github/scripts/registry.py'
spec = importlib.util.spec_from_file_location('registry', path)
registry = importlib.util.module_from_spec(spec)
spec.loader.exec_module(registry)


class Response(io.BytesIO):
    pass


class RegistryTests(unittest.TestCase):
    def test_existing_manifest(self):
        with patch.object(registry.urllib.request, 'urlopen', side_effect=[Response(b'{"token":"x"}'), Response(b'{}')]):
            self.assertTrue(registry.manifest_exists('owner', 'image', '1.2.3', 'user', 'secret'))

    def test_missing_manifest(self):
        error = urllib.error.HTTPError('url', 404, 'missing', {}, None)
        with patch.object(registry.urllib.request, 'urlopen', side_effect=[Response(b'{"token":"x"}'), error]):
            self.assertFalse(registry.manifest_exists('owner', 'image', '1.2.3', 'user', 'secret'))

    def test_auth_error_fails_closed(self):
        error = urllib.error.HTTPError('url', 403, 'denied', {}, None)
        with patch.object(registry.urllib.request, 'urlopen', side_effect=[Response(b'{"token":"x"}'), error]):
            with self.assertRaises(urllib.error.HTTPError):
                registry.manifest_exists('owner', 'image', '1.2.3', 'user', 'secret')


if __name__ == '__main__':
    unittest.main()
