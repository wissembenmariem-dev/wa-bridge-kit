import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import whatsapp


class BridgeHeadersTest(unittest.TestCase):
    def test_env_variable_wins(self):
        with mock.patch.dict(os.environ, {"WA_BRIDGE_KEY": " from-env \n"}):
            self.assertEqual(whatsapp._bridge_headers(), {"X-API-KEY": "from-env"})

    def test_falls_back_to_key_file(self):
        with tempfile.TemporaryDirectory() as home:
            key_dir = Path(home, ".config", "wa-bridge")
            key_dir.mkdir(parents=True)
            (key_dir / "api-key").write_text("from-file\n", encoding="utf-8")
            env = {k: v for k, v in os.environ.items() if k != "WA_BRIDGE_KEY"}
            env.update({"HOME": home, "USERPROFILE": home})
            with mock.patch.dict(os.environ, env, clear=True):
                self.assertEqual(whatsapp._bridge_headers(), {"X-API-KEY": "from-file"})

    def test_empty_when_nothing_configured(self):
        with tempfile.TemporaryDirectory() as home:
            env = {k: v for k, v in os.environ.items() if k != "WA_BRIDGE_KEY"}
            env.update({"HOME": home, "USERPROFILE": home})
            with mock.patch.dict(os.environ, env, clear=True):
                self.assertEqual(whatsapp._bridge_headers(), {"X-API-KEY": ""})


if __name__ == "__main__":
    unittest.main()
